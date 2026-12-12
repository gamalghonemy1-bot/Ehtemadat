/// Fill these after creating the Appwrite project.
/// Leave projectId empty to keep using the bundled data.
class Config {
  static const endpoint = 'https://cloud.appwrite.io/v1'; // copy yours from Settings
  static const projectId = '';
  static const databaseId = 'ehtemadat';
  static bool get enabled => projectId.isNotEmpty;
}
