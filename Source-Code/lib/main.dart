import 'package:material_ui/material_ui.dart';
import 'app.dart';
import 'state/notification_service.dart';
import 'state/savevia_storage.dart';
import 'state/savevia_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = SaveviaStore(
    storage: SharedPreferencesStorage(),
    notificationBackend: LocalNotificationBackend(),
  );
  await store.loadFromStorage();
  if (store.notificationSettings.enabled) {
    await store.syncAutomaticReminders();
  }
  runApp(SaveviaApp(store: store));
}
