import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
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
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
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
  final _som = AudioPlayer();

  @override
  void initState() {
    super.initState();
    Timer.periodic(Duration(seconds: 1), (timer) async {
      setState(() {
        _horario = DateTime.now();
      });

      if (_alarme != null &&
          _alarme!.hour == _horario.hour &&
          _alarme!.minute == _horario.minute) {
        _som.setReleaseMode(ReleaseMode.loop);
        _som.play(AssetSource("musiquinha_alarme.wav"));
        _alarme = null;
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => JogoDaVelha()),
        );
        _som.stop();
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
                var dia = DateTime(_horario.year,_horario.month,_horario.day,_alarme!.hour,_alarme!.minute);
                if(dia.isBefore(_horario)){
                  dia = dia.add (Duration(days: 1));
                }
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
