import 'dart:async';

import 'package:alarm/alarm.dart';

import 'package:material_ui/material_ui.dart';

import 'tic_tac_toe.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Alarm.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Acordou?',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: const Color.fromARGB(255, 255, 0, 0)),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  DateTime _horario = DateTime.now();
  TimeOfDay? _alarme;
  @override
  void initState() {
    super.initState();
    Timer.periodic(Duration(seconds: 1), (timer) async {
      setState(() {
        _horario = DateTime.now();
      });
    });
    Alarm.ringing.listen((tocando) async {
      if (tocando.alarms.isNotEmpty) {
        final jogou = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => JogoDaVelha()),
        );
        if (jogou == true) {
          await Alarm.stop(1);
          _alarme = null;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            Text(
              '${_horario.hour.toString().padLeft(2, "0")}:${_horario.minute.toString().padLeft(2, "0")}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            ElevatedButton(
              onPressed: () async {
                _alarme = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (_alarme != null) {
                  var dia = DateTime(
                    _horario.year,
                    _horario.month,
                    _horario.day,
                    _alarme!.hour,
                    _alarme!.minute,
                  );
                  if (dia.isBefore(_horario)) {
                    dia = dia.add(Duration(days: 1));
                  }
                  final ficha = AlarmSettings(
                    id: 1,
                    dateTime: dia,
                    assetAudioPath: "assets/musiquinha_alarme.wav",
                    androidStopAlarmOnTermination: false,
                    notificationSettings: NotificationSettings(
                      title: "Acordou?",
                      body: "",
                      androidStopAlarmOnDismiss: false,
                    ),
                    volumeSettings: VolumeSettings.fixed(
                      volume: 1,
                      volumeEnforced: true,
                    ),
                  );
                  await Alarm.set(alarmSettings: ficha);
                }
              },
              child: Text("Criar Alarme"),
            ),
            Text(
              _alarme == null
                  ? "Nenhum Alarme"
                  : '${_alarme!.hour.toString().padLeft(2, "0")}:${_alarme!.minute.toString().padLeft(2, "0")}',
            ),
          ],
        ),
      ),
    );
  }
}
