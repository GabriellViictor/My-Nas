import 'dart:async';
import 'dart:ui';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../server/local_server.dart';

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  // Cria o canal de notificação manualmente para garantir
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'my_foreground', // id
    'NAS Server', // title
    description: 'Este canal é usado para o servidor NAS',
    importance: Importance.low, 
  );

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false, // IMPORTANTE: False para não crashar ao abrir
      isForegroundMode: true,
      
      // Estes IDs devem bater com o canal criado acima
      notificationChannelId: 'my_foreground',
      initialNotificationTitle: 'Gabriel NAS',
      initialNotificationContent: 'Servidor parado',
      foregroundServiceNotificationId: 888,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onStart,
    ),
  );
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  // Inicia o servidor HTTP
  await LocalServer.start();

  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });

    service.on('stopService').listen((event) {
      service.stopSelf();
    });
  }

  service.on('stopService').listen((event) {
    service.stopSelf();
  });
  
  // Atualiza notificação
  if (service is AndroidServiceInstance) {
    service.setForegroundNotificationInfo(
      title: "Gabriel NAS",
      content: "Servidor Rodando (IP Disponível)",
    );
  }
}