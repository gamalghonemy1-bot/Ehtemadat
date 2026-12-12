/// Fill these after creating the Appwrite project.
/// Leave projectId empty to keep using the bundled data.
class Config {
  static const endpoint = 'https://fra.cloud.appwrite.io/v1'; // copy yours from Settings
  static const projectId = '6b1c9e2f0000481282e3';
  static const databaseId = '6b1cbe8f0022610ebdab';
  static bool get enabled => projectId.isNotEmpty;
}
