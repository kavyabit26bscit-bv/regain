import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/user_account.dart';
import '../utils/id_generator.dart';

class AuthResult {
  const AuthResult({
    required this.success,
    required this.message,
    this.account,
    this.demoResetCode,
  });

  final bool success;
  final String message;
  final UserAccount? account;
  final String? demoResetCode;
}

/// Offline local authentication service backed by SharedPreferences.
///
/// NOTE: For local demo/prototype use only. Production builds should replace
/// this with a remote authentication backend and OS-backed key storage.
class AuthService {
  AuthService([this._preferences]);

  SharedPreferences? _preferences;
  final Random _random = Random();
  final Map<String, String> _pendingResetCodes = <String, String>{};

  Future<SharedPreferences> _prefs() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _generateSalt() {
    return List<String>.generate(
      16,
      (_) => _random.nextInt(16).toRadixString(16),
    ).join();
  }

  /// Lightweight salted iterative hash (FNV-1a style) so raw passwords are
  /// never stored in SharedPreferences.
  String _hashPassword(String password, String salt) {
    final input = utf8.encode('$salt::$password::regainid_local');
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (var round = 0; round < 64; round++) {
      for (final byte in input) {
        h1 = ((h1 ^ (byte + round)) * 0x01000193) & 0xFFFFFFFF;
        h2 = ((h2 ^ (byte ^ round)) * 0x85EBCA6B) & 0xFFFFFFFF;
      }
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}'
        '${h2.toRadixString(16).padLeft(8, '0')}';
  }

  Future<List<UserAccount>> _loadAccounts() async {
    try {
      final prefs = await _prefs();
      final raw = prefs.getString(AppConstants.storageUserAccountsKey);
      if (raw == null || raw.isEmpty) {
        return <UserAccount>[];
      }
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return <UserAccount>[];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(UserAccount.fromJson)
          .toList();
    } catch (_) {
      return <UserAccount>[];
    }
  }

  Future<void> _saveAccounts(List<UserAccount> accounts) async {
    final prefs = await _prefs();
    final encoded = jsonEncode(accounts.map((item) => item.toJson()).toList());
    await prefs.setString(AppConstants.storageUserAccountsKey, encoded);
  }

  Future<UserAccount?> loadActiveAccount() async {
    final prefs = await _prefs();
    final activeEmail = prefs.getString(AppConstants.storageActiveSessionKey);
    if (activeEmail == null || activeEmail.isEmpty) {
      return null;
    }
    final accounts = await _loadAccounts();
    for (final account in accounts) {
      if (account.email == activeEmail) {
        return account;
      }
    }
    return null;
  }

  Future<bool> isGuestMode() async {
    final prefs = await _prefs();
    return prefs.getBool(AppConstants.storageGuestModeKey) ?? false;
  }

  Future<void> setGuestMode(bool enabled) async {
    final prefs = await _prefs();
    await prefs.setBool(AppConstants.storageGuestModeKey, enabled);
    if (enabled) {
      await prefs.remove(AppConstants.storageActiveSessionKey);
    }
  }

  Future<AuthResult> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final cleanName = fullName.trim();
    final cleanEmail = _normalizeEmail(email);

    if (cleanName.length < 2) {
      return const AuthResult(
        success: false,
        message: 'Please enter your full name.',
      );
    }
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      return const AuthResult(
        success: false,
        message: 'Please enter a valid email address.',
      );
    }
    if (password.length < 6) {
      return const AuthResult(
        success: false,
        message: 'Password must be at least 6 characters long.',
      );
    }

    final accounts = await _loadAccounts();
    if (accounts.any((item) => item.email == cleanEmail)) {
      return const AuthResult(
        success: false,
        message: 'An account with this email already exists on this device.',
      );
    }

    final salt = _generateSalt();
    final account = UserAccount(
      id: IdGenerator.create('usr'),
      fullName: cleanName,
      email: cleanEmail,
      passwordSalt: salt,
      passwordHash: _hashPassword(password, salt),
      createdAt: DateTime.now(),
    );
    accounts.add(account);
    await _saveAccounts(accounts);

    final prefs = await _prefs();
    await prefs.setString(AppConstants.storageActiveSessionKey, cleanEmail);
    await prefs.setBool(AppConstants.storageGuestModeKey, false);

    return AuthResult(
      success: true,
      message: 'Local account created successfully.',
      account: account,
    );
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = _normalizeEmail(email);
    if (!cleanEmail.contains('@')) {
      return const AuthResult(
        success: false,
        message: 'Enter a valid email address.',
      );
    }
    if (password.isEmpty) {
      return const AuthResult(
        success: false,
        message: 'Enter your password.',
      );
    }

    final accounts = await _loadAccounts();
    UserAccount? match;
    for (final item in accounts) {
      if (item.email == cleanEmail) {
        match = item;
        break;
      }
    }

    if (match == null) {
      return const AuthResult(
        success: false,
        message: 'No local account found for that email. Try signing up.',
      );
    }

    final candidateHash = _hashPassword(password, match.passwordSalt);
    if (candidateHash != match.passwordHash) {
      return const AuthResult(
        success: false,
        message: 'Incorrect password. Try again or reset your password.',
      );
    }

    final prefs = await _prefs();
    await prefs.setString(AppConstants.storageActiveSessionKey, cleanEmail);
    await prefs.setBool(AppConstants.storageGuestModeKey, false);

    return AuthResult(
      success: true,
      message: 'Welcome back, ${match.fullName}.',
      account: match,
    );
  }

  Future<AuthResult> requestPasswordReset({required String email}) async {
    final cleanEmail = _normalizeEmail(email);
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      return const AuthResult(
        success: false,
        message: 'Please enter a valid registered email address.',
      );
    }

    final accounts = await _loadAccounts();
    final exists = accounts.any((item) => item.email == cleanEmail);
    if (!exists) {
      return const AuthResult(
        success: false,
        message: 'No local account matches that email address.',
      );
    }

    final code = (100000 + _random.nextInt(900000)).toString();
    _pendingResetCodes[cleanEmail] = code;

    return AuthResult(
      success: true,
      message: 'Verification code generated for offline reset.',
      demoResetCode: code,
    );
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final cleanEmail = _normalizeEmail(email);
    final expected = _pendingResetCodes[cleanEmail];

    if (expected == null || code.trim() != expected) {
      return const AuthResult(
        success: false,
        message: 'Invalid verification code. Please check and try again.',
      );
    }
    if (newPassword.length < 6) {
      return const AuthResult(
        success: false,
        message: 'New password must be at least 6 characters long.',
      );
    }

    final accounts = await _loadAccounts();
    final index = accounts.indexWhere((item) => item.email == cleanEmail);
    if (index == -1) {
      return const AuthResult(
        success: false,
        message: 'Account could not be found.',
      );
    }

    final newSalt = _generateSalt();
    accounts[index] = accounts[index].copyWith(
      passwordSalt: newSalt,
      passwordHash: _hashPassword(newPassword, newSalt),
    );
    await _saveAccounts(accounts);
    _pendingResetCodes.remove(cleanEmail);

    return AuthResult(
      success: true,
      message: 'Password updated. You can now sign in.',
      account: accounts[index],
    );
  }

  Future<void> logout() async {
    final prefs = await _prefs();
    await prefs.remove(AppConstants.storageActiveSessionKey);
    await prefs.setBool(AppConstants.storageGuestModeKey, false);
  }

  Future<AuthResult> updateProfileName({
    required String email,
    required String fullName,
  }) async {
    final cleanName = fullName.trim();
    if (cleanName.length < 2) {
      return const AuthResult(
        success: false,
        message: 'Name must be at least 2 characters long.',
      );
    }
    final cleanEmail = _normalizeEmail(email);
    final accounts = await _loadAccounts();
    final index = accounts.indexWhere((item) => item.email == cleanEmail);
    if (index == -1) {
      return const AuthResult(
        success: false,
        message: 'Active account not found.',
      );
    }
    accounts[index] = accounts[index].copyWith(fullName: cleanName);
    await _saveAccounts(accounts);
    return AuthResult(
      success: true,
      message: 'Profile name updated.',
      account: accounts[index],
    );
  }
}
