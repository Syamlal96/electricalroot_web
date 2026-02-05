import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class GoogleDriveService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      drive.DriveApi.driveAppdataScope,
      drive.DriveApi.driveFileScope,
    ],
  );

  GoogleSignInAccount? _currentUser;
  GoogleSignInAccount? get currentUser => _currentUser;

  // Login
  Future<GoogleSignInAccount?> signIn() async {
    try {
      _currentUser = await _googleSignIn.signIn();
      return _currentUser;
    } catch (e) {
      print('Sign in error: $e');
      return null;
    }
  }

  // Logout
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _currentUser = null;
  }

  // Check if signed in
  Future<GoogleSignInAccount?> signInSilently() async {
    _currentUser = await _googleSignIn.signInSilently();
    return _currentUser;
  }

  // Get Authenticated Client
  Future<Map<String, String>?> _getAuthHeaders() async {
    return await _currentUser?.authHeaders;
  }

  // Upload Backup
  Future<String?> uploadBackup(Map<String, dynamic> data) async {
    if (_currentUser == null) return null;

    final client = GoogleAuthClient(await _getAuthHeaders() ?? {});
    final driveApi = drive.DriveApi(client);

    final filename = "electrical_root_backup_${DateTime.now().millisecondsSinceEpoch}.json";
    final content = jsonEncode(data);
    final List<int> contentBytes = utf8.encode(content);
    final media = drive.Media(Stream.value(contentBytes), contentBytes.length);

    try {
      // 1. Check if backup folder exists or use root
      // ideally we search for a specific folder, but for simplicity let's save to root
      // or "ElectricalRootBackup" folder
      
      final drive.File fileMetadata = drive.File();
      fileMetadata.name = filename;
      fileMetadata.mimeType = "application/json";
      // fileMetadata.parents = ["appDataFolder"]; // Keep it in specific folder if needed

      final result = await driveApi.files.create(
        fileMetadata,
        uploadMedia: media,
      );
      
      return result.id;
    } catch (e) {
      print("Upload Error: $e");
      throw e;
    } finally {
      client.close();
    }
  }

  // List Backups
  Future<List<drive.File>> listBackups() async {
    if (_currentUser == null) return [];
    
    final client = GoogleAuthClient(await _getAuthHeaders() ?? {});
    final driveApi = drive.DriveApi(client);
    
    try {
      final fileList = await driveApi.files.list(
        q: "name contains 'electrical_root_backup' and trashed = false",
        orderBy: "createdTime desc",
        $fields: "files(id, name, createdTime, size)", // Explicitly request size
      );
       //  spaces: "appDataFolder" if using appDataFolder
      return fileList.files ?? [];
    } catch (e) {
      print("List Error: $e");
      return [];
    } finally {
      client.close();
    }
  }

  // Download Backup
  Future<Map<String, dynamic>?> downloadBackup(String fileId) async {
    if (_currentUser == null) return null;

    final client = GoogleAuthClient(await _getAuthHeaders() ?? {});
    final driveApi = drive.DriveApi(client);

    try {
      final drive.Media media = await driveApi.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;
      
      final List<int> dataStore = [];
      await media.stream.forEach((element) {
        dataStore.addAll(element);
      });
      
      final String jsonString = utf8.decode(dataStore);
      return jsonDecode(jsonString);
    } catch (e) {
      print("Download Error: $e");
      return null;
    } finally {
      client.close();
    }
  }
}

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }
}
