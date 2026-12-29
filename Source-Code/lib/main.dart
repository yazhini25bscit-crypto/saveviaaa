import 'package:material_ui/material_ui.dart';
import 'app.dart';
import 'state/savevia_storage.dart';
import 'state/savevia_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = SaveviaStore(storage: SharedPreferencesStorage());
  await store.loadFromStorage();
  runApp(SaveviaApp(store: store));
}
