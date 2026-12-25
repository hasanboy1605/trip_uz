import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:appwrite/appwrite.dart';
class WriteClient {
  WriteClient({this._account, this._storage});
  final Account? _account;
  final Storage? _storage;
  static const bucket = String.fromEnvironment(
    'APPWRITE_BUCKET',
    defaultValue: '6b252fe7002159702eb5',
  );
  static const project = String.fromEnvironment(
    'APPWRITE_PROJECT',
    defaultValue: '6b252fbd0004d083e68b',
  );
  static const endpoint = String.fromEnvironment(
    'APPWRITE_ENDPOINT',
    defaultValue: 'https://fra.cloud.appwrite.io/v1',
  );
  static final _client = Client()
    ..setEndpoint(endpoint)
    ..setProject(project);
  static final _sharedAccount = Account(_client);
  static final _sharedStorage = Storage(_client);
  Account get account => _account ?? _sharedAccount;
  Storage get storage => _storage ?? _sharedStorage;
  static String url(String id) =>
      '$endpoint/storage/buckets/$bucket/files/$id/view?project=$project';
  Future<List<String>> _permissions(bool visible) async {
    String user;
    try {
      user = (await account.get()).$id;
    } on AppwriteException catch (e) {
      if (e.code != 401) rethrow;
      user = (await account.createAnonymousSession()).userId;
    }
    final owner = Role.user(user);
    return [
      Permission.read(visible ? Role.any() : owner),
      Permission.update(owner),
      Permission.delete(owner),
    ];
  }
  Future<String> upload(Uint8List png, {required bool profile}) async {
    final permissions = await _permissions(!profile);
    final name = profile ? 'profile.png' : 'trip.png';
    if (kIsWeb) {
      final response = await _client.call(
        .post,
        path: '/storage/buckets/$bucket/files',
        headers: {'content-type': 'multipart/form-data', 'accept': 'application/json'},
        params: {
          'fileId': ID.unique(),
          'permissions': permissions,
          'file': http.MultipartFile(
            'file',
            Stream.value(png),
            png.length,
            filename: name,
            contentType: http.MediaType('image', 'png'),
          ),
        },
      );
      return response.data[r'$id'] as String;
    }
    final dir = await Directory.systemTemp.createTemp('trip_uz_');
    final file = File('${dir.path}/$name');
    try {
      await file.writeAsBytes(png);
      final result = await storage.createFile(
        bucketId: bucket,
        fileId: ID.unique(),
        file: InputFile.fromPath(path: file.path, contentType: 'image/png'),
        permissions: permissions,
      );
      return result.$id;
    } finally {
      try {
        if (await file.exists()) await file.delete();
        await dir.delete();
      } on FileSystemException catch (error) {
        debugPrint('Vaqtinchalik faylni tozalash: ${error.message}');
      }
    }
  }
  Future<Uint8List> read(String id) => storage.getFileView(bucketId: bucket, fileId: id);
  Future<void> discard(String id) async {
    try {
      await storage.deleteFile(bucketId: bucket, fileId: id);
    } on AppwriteException catch (error) {
      if (error.code == 404) return;
      await storage.updateFile(
        bucketId: bucket,
        fileId: id,
        permissions: await _permissions(false),
      );
    }
  }
}
