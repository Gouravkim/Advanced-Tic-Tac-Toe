import 'dart:async';
import 'dart:math';
import 'package:firebase_database/firebase_database.dart';
import '../models/player_profile.dart';
import '../game/game_state.dart';

enum RoomStatus { waiting, playing, finished }
enum OnlinePlayerRole { host, guest }

class MultiplayerService {
  static final MultiplayerService _instance = MultiplayerService._internal();
  factory MultiplayerService() => _instance;
  MultiplayerService._internal();

  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final Random _random = Random();
  
  String? _roomId;
  String? _playerId;
  OnlinePlayerRole? _role;
  StreamSubscription? _roomSubscription;
  
  // Callbacks
  Function(GameState)? onGameStateUpdate;
  Function(String)? onPlayerJoined;
  Function(String)? onPlayerLeft;
  Function(String)? onChatMessage;

  String? get roomId => _roomId;
  String? get playerId => _playerId;
  OnlinePlayerRole? get role => _role;
  bool get isHost => _role == OnlinePlayerRole.host;

  // Generate a 6-character room code
  String _generateRoomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return String.fromCharCodes(
      Iterable.generate(6, (_) => chars.codeUnitAt(_random.nextInt(chars.length)))
    );
  }

  // Create a new room
  Future<String> createRoom(PlayerProfile player) async {
    _playerId = player.userId;
    _role = OnlinePlayerRole.host;
    _roomId = _generateRoomCode();

    final roomRef = _database.ref('rooms/$_roomId');
    
    await roomRef.set({
      'roomId': _roomId,
      'hostId': _playerId,
      'hostName': player.name,
      'guestId': null,
      'guestName': null,
      'status': RoomStatus.waiting.name,
      'createdAt': ServerValue.timestamp,
      'gameState': _getInitialGameState(),
      'currentTurn': 'x',
      'winner': null,
    });

    _listenToRoom();
    return _roomId!;
  }

  // Join an existing room
  Future<bool> joinRoom(String roomCode, PlayerProfile player) async {
    _playerId = player.userId;
    _role = OnlinePlayerRole.guest;
    _roomId = roomCode.toUpperCase();

    final roomRef = _database.ref('rooms/$_roomId');
    final snapshot = await roomRef.get();

    if (!snapshot.exists) {
      return false; // Room doesn't exist
    }

    final data = snapshot.value as Map<dynamic, dynamic>;
    final status = data['status'] as String;

    if (status != RoomStatus.waiting.name) {
      return false; // Room is not available
    }

    // Join the room
    await roomRef.update({
      'guestId': _playerId,
      'guestName': player.name,
      'status': RoomStatus.playing.name,
    });

    _listenToRoom();
    return true;
  }

  // Listen to room changes
  void _listenToRoom() {
    _roomSubscription?.cancel();
    
    final roomRef = _database.ref('rooms/$_roomId');
    _roomSubscription = roomRef.onValue.listen((event) {
      if (event.snapshot.value == null) return;

      final data = event.snapshot.value as Map<dynamic, dynamic>;
      
      // Check if guest joined
      if (data['guestId'] != null && data['guestId'] != _playerId) {
        onPlayerJoined?.call(data['guestName'] ?? 'Opponent');
      }

      // Update game state
      final gameState = _parseGameState(data['gameState'] as Map<dynamic, dynamic>);
      onGameStateUpdate?.call(gameState);
    });
  }

  // Update game state
  Future<void> updateGameState(GameState gameState) async {
    if (_roomId == null) return;

    final roomRef = _database.ref('rooms/$_roomId');
    await roomRef.update({
      'gameState': _serializeGameState(gameState),
      'currentTurn': gameState.currentPlayer == Player.x ? 'x' : 'o',
    });
  }

  // Make a move
  Future<void> makeMove(int row, int col, GameState gameState) async {
    if (_roomId == null) return;

    // Verify it's this player's turn
    final isMyTurn = (isHost && gameState.currentPlayer == Player.x) ||
                     (!isHost && gameState.currentPlayer == Player.o);
    
    if (!isMyTurn) return;

    // Update local state
    if (gameState.phase == GamePhase.placement) {
      gameState.placePiece(row, col);
    } else if (gameState.phase == GamePhase.movement) {
      gameState.movePiece(row, col);
    }

    // Sync to Firebase
    await updateGameState(gameState);
  }

  // Send chat message
  Future<void> sendChatMessage(String message) async {
    if (_roomId == null || _playerId == null) return;

    final chatRef = _database.ref('rooms/$_roomId/chat').push();
    await chatRef.set({
      'senderId': _playerId,
      'message': message,
      'timestamp': ServerValue.timestamp,
    });
  }

  // Leave room
  Future<void> leaveRoom() async {
    if (_roomId == null) return;

    await _database.ref('rooms/$_roomId').update({
      'status': RoomStatus.finished.name,
      if (isHost) 'hostId': null else 'guestId': null,
    });

    _roomSubscription?.cancel();
    _roomId = null;
    _playerId = null;
    _role = null;
  }

  // Serialize game state for Firebase
  Map<String, dynamic> _serializeGameState(GameState state) {
    return {
      'phase': state.phase.name,
      'currentPlayer': state.currentPlayer == Player.x ? 'x' : 'o',
      'board': state.board.map((row) => 
        row.map((cell) => cell.player == null ? null : 
          (cell.player == Player.x ? 'x' : 'o')).toList()
      ).toList(),
      'xContainers': state.xContainers.map((c) => {
        'isUsed': c.isUsed,
        'isSelected': c.isSelected,
      }).toList(),
      'oContainers': state.oContainers.map((c) => {
        'isUsed': c.isUsed,
        'isSelected': c.isSelected,
      }).toList(),
    };
  }

  // Parse game state from Firebase
  GameState _parseGameState(Map<dynamic, dynamic> data) {
    final state = GameState();
    
    state.phase = GamePhase.values.firstWhere(
      (p) => p.name == data['phase'],
      orElse: () => GamePhase.placement,
    );
    
    state.currentPlayer = data['currentPlayer'] == 'x' ? Player.x : Player.o;
    
    final boardData = data['board'] as List<dynamic>;
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        final cellValue = boardData[r][c];
        if (cellValue != null) {
          state.board[r][c].player = cellValue == 'x' ? Player.x : Player.o;
        }
      }
    }
    
    return state;
  }

  // Get initial game state
  Map<String, dynamic> _getInitialGameState() {
    return _serializeGameState(GameState());
  }

  // Cleanup
  void dispose() {
    _roomSubscription?.cancel();
  }
}