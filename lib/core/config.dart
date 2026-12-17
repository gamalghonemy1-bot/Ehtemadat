/// Public Appwrite values (not secrets).
/// Leave projectId empty to keep using the bundled data.
class Config {
  static const endpoint = 'https://fra.cloud.appwrite.io/v1';
  static const projectId = '6b1c9e2f0000481282e3';
  static const databaseId = '6b1cbe8f0022610ebdab';
  static const bucketId = 'product-images';
  /// Optional access code asked on the welcome screen (empty = no code). Client-side only.
  static const accessCode = '';
  static bool get enabled => projectId.isNotEmpty;
}
