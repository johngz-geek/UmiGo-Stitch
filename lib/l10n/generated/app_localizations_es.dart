// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'UmiGo';

  @override
  String get tabDiscover => 'Descubrir';

  @override
  String get tabMoment => 'Momentos';

  @override
  String get tabLive => 'En vivo';

  @override
  String get tabMessage => 'Mensajes';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get settings => 'Configuración';

  @override
  String get accountSettings => 'Configuración de cuenta';

  @override
  String get privacySettings => 'Privacidad';

  @override
  String get notificationSettings => 'Notificaciones';

  @override
  String get themeAppearance => 'Tema y apariencia';

  @override
  String get language => 'Idioma';

  @override
  String get blockedUsers => 'Usuarios bloqueados';

  @override
  String get aboutUs => 'Acerca de';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get nickname => 'Apodo';

  @override
  String get bio => 'Biografía';

  @override
  String get birthday => 'Cumpleaños';

  @override
  String get gender => 'Género';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get phoneNumber => 'Teléfono';

  @override
  String get emailAddress => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get linkedAccounts => 'Cuentas vinculadas';

  @override
  String get accountRegion => 'Región';

  @override
  String get darkMode => 'Modo oscuro';

  @override
  String get lightMode => 'Modo claro';

  @override
  String get systemDefault => 'Predeterminado del sistema';

  @override
  String get onlineStatus => 'Estado en línea';

  @override
  String get profileVisibility => 'Visibilidad del perfil';

  @override
  String get allowVisitors => 'Permitir visitantes';

  @override
  String get messageNotifications => 'Notificaciones de mensajes';

  @override
  String get giftNotifications => 'Notificaciones de regalos';

  @override
  String get liveNotifications => 'Notificaciones de en vivo';

  @override
  String get searchBlocked => 'Buscar usuarios bloqueados...';

  @override
  String get unblock => 'Desbloquear';

  @override
  String blockedDate(String date) {
    return 'Bloqueado el $date';
  }

  @override
  String get version => 'Versión';

  @override
  String get termsOfService => 'Términos de servicio';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get contactUs => 'Contáctanos';

  @override
  String get levelHub => 'Centro de niveles';

  @override
  String get charmLevel => 'Nivel de encanto';

  @override
  String get battleLevel => 'Nivel de batalla';

  @override
  String get currentLevel => 'Nivel actual';

  @override
  String get nextLevel => 'Siguiente nivel';

  @override
  String levelProgress(int current, int total) {
    return '$current / $total XP';
  }

  @override
  String get followers => 'Seguidores';

  @override
  String get following => 'Siguiendo';

  @override
  String get likes => 'Me gusta';

  @override
  String get wallet => 'Billetera';

  @override
  String get level => 'Nivel';

  @override
  String get tasks => 'Tareas';

  @override
  String get store => 'Tienda';

  @override
  String get gifts => 'Regalos';

  @override
  String get medals => 'Medallas';

  @override
  String get moments => 'Momentos';

  @override
  String get hallOfFame => 'Salón de la fama';

  @override
  String get loadError => 'Error';

  @override
  String get voiceBio => 'Bio de voz';

  @override
  String get changeFrame => 'Cambiar marco';

  @override
  String get available => 'Disponible';

  @override
  String get uid => 'UID';

  @override
  String get copy => 'Copiar';

  @override
  String get security => 'Seguridad';

  @override
  String get spanish => 'Español';

  @override
  String get english => 'English';

  @override
  String get portuguese => 'Português';

  @override
  String get male => 'Masculino';

  @override
  String get female => 'Femenino';

  @override
  String get dangerZone => 'Zona de peligro';

  @override
  String get twoFactorAuth => '2FA';

  @override
  String get welcome => 'Bienvenido';

  @override
  String get enterPhoneToStart => 'Ingresa tu número para comenzar';

  @override
  String get continueButton => 'Continuar';

  @override
  String get newHereCreateAccount => '¿Nuevo aquí? Crear cuenta';

  @override
  String get verification => 'Verificación';

  @override
  String enterCodeSentTo(String phone) {
    return 'Ingresa el código enviado a $phone';
  }

  @override
  String get demoUse => '(Demo: usa 123456)';

  @override
  String get verify => 'Verificar';

  @override
  String resendIn(int seconds) {
    return 'Reenviar en ${seconds}s';
  }

  @override
  String get resendCode => 'Reenviar código';

  @override
  String get typeMessage => 'Escribe un mensaje...';

  @override
  String get online => 'En línea';

  @override
  String get placeholderNextModule =>
      'Esta sección se implementará en el próximo módulo';

  @override
  String get signUp => 'Registrarse';

  @override
  String get tagline => 'Conecta. Habla. Divierte.';

  @override
  String get globalChat => 'Chat Global';

  @override
  String members(String count) {
    return '$count miembros';
  }

  @override
  String get family => 'Familia';

  @override
  String onlineCount(String count) {
    return '$count en línea';
  }

  @override
  String get all => 'Todos';

  @override
  String get friends => 'Amigos';

  @override
  String get official => 'Oficial';

  @override
  String get sendImage => 'Enviar imagen';

  @override
  String get withdraw => 'Retirar';

  @override
  String get coins => 'Monedas';

  @override
  String get diamonds => 'Diamantes';

  @override
  String get withdrawalMethod => 'Método de retiro';

  @override
  String get amount => 'Cantidad';

  @override
  String get confirm => 'Confirmar';

  @override
  String get withdrawalSuccess => 'Solicitud de retiro enviada';

  @override
  String get dailyTasks => 'Tareas diarias';

  @override
  String get weeklyTasks => 'Tareas semanales';

  @override
  String get claim => 'Reclamar';

  @override
  String get claimed => 'Reclamado';

  @override
  String taskReward(int coins) {
    return '+$coins monedas';
  }

  @override
  String get noTasks => 'No hay tareas disponibles';

  @override
  String get noTransactions => 'No hay transacciones';

  @override
  String get giftsReceived => 'Regalos recibidos';

  @override
  String fromSender(String sender) {
    return 'De $sender';
  }

  @override
  String get noGiftsYet => 'Aún no hay regalos';

  @override
  String get noRankingsYet => 'Aún no hay clasificaciones';

  @override
  String get noMedalsYet => 'Aún no hay medallas';

  @override
  String get noMomentsYet => 'Aún no hay momentos';

  @override
  String get myMoments => 'Mis momentos';

  @override
  String likesCount(int count) {
    return '$count me gusta';
  }

  @override
  String commentsCount(int count) {
    return '$count comentarios';
  }

  @override
  String get visitorLog => 'Registro de visitantes';

  @override
  String get voiceMatchHistory => 'Historial de Voice Match';

  @override
  String get newVisitor => 'Nuevo';

  @override
  String durationMinutes(int min) {
    return '$min min';
  }

  @override
  String get incoming => 'Entrante';

  @override
  String get outgoing => 'Saliente';

  @override
  String get noVisitorsYet => 'Aún no hay visitantes';

  @override
  String get noHistoryYet => 'Aún no hay historial';

  @override
  String get justNow => 'Justo ahora';

  @override
  String minutesAgo(int minutes) {
    return 'hace ${minutes}m';
  }

  @override
  String hoursAgo(int hours) {
    return 'hace ${hours}h';
  }

  @override
  String daysAgo(int days) {
    return 'hace ${days}d';
  }

  @override
  String get allMedals => 'Todas';

  @override
  String get unlocked => 'Desbloqueadas';

  @override
  String get locked => 'Bloqueadas';

  @override
  String get medalLocked => 'Bloqueada';

  @override
  String get charmRanking => 'Clasificación de Encanto';

  @override
  String get battleRanking => 'Clasificación de Batalla';

  @override
  String get rank => 'Rango';

  @override
  String get score => 'Puntuación';

  @override
  String get paypal => 'PayPal';

  @override
  String get bankTransfer => 'Transferencia bancaria';

  @override
  String get crypto => 'Cripto';

  @override
  String get invalidAmount => 'Por favor ingresa una cantidad válida';

  @override
  String get amountMustBePositive => 'La cantidad debe ser mayor a cero';
}
