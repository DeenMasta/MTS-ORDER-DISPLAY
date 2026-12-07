import 'data/repositories/device_identity_repository.dart';
import 'data/repositories/display_settings_repository.dart';
import 'data/repositories/display_session_repository.dart';
import 'data/repositories/kitchen_repository.dart';
import 'data/repositories/pairing_repository.dart';
import 'data/services/app_database.dart';
import 'data/services/app_version_service.dart';
import 'data/services/display_settings_store.dart';
import 'data/services/kitchen_alert_player.dart';
import 'data/services/pos_connection_service.dart';
import 'data/services/database_session_storage.dart';
import 'data/services/secure_session_storage.dart';
import 'data/services/ticket_store.dart';
import 'ui/features/kitchen/view_models/kitchen_board_view_model.dart';
import 'ui/features/pairing/view_models/pairing_view_model.dart';
import 'ui/features/session/view_models/session_view_model.dart';
import 'ui/core/app_version_view_model.dart';

class AppDependencies {
  AppDependencies() {
    final sessionRepository = StoredDisplaySessionRepository(
      storage: ResilientSessionStorage(
        secureStorage: SecureSessionStorage(),
        fallbackStorage: DatabaseSessionStorage(openDatabase: AppDatabase.open),
      ),
    );
    final connection = PosConnectionService();
    final deviceIdentityRepository = SecureDeviceIdentityRepository();
    final pairingRepository = LanPairingRepository(connection: connection);
    sessionViewModel = SessionViewModel(sessionRepository: sessionRepository);
    appVersionViewModel = AppVersionViewModel(
      appVersionService: BundledPubspecAppVersionService(),
    );
    pairingViewModel = PairingViewModel(
      pairingRepository: pairingRepository,
      deviceIdentityRepository: deviceIdentityRepository,
      sessionRepository: sessionRepository,
    );
    kitchenBoardViewModel = KitchenBoardViewModel(
      repository: StoredKitchenRepository(
        connection: connection,
        pairingRepository: pairingRepository,
        deviceIdentityRepository: deviceIdentityRepository,
        store: TicketStore(openDatabase: AppDatabase.open),
      ),
      settingsRepository: StoredDisplaySettingsRepository(
        store: DisplaySettingsStore(openDatabase: AppDatabase.open),
      ),
      alertPlayer: BuiltInKitchenAlertPlayer(),
    );
  }

  late final KitchenBoardViewModel kitchenBoardViewModel;
  late final AppVersionViewModel appVersionViewModel;
  late final PairingViewModel pairingViewModel;
  late final SessionViewModel sessionViewModel;
}
