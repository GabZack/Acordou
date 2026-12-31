import 'dart:async';

import 'dart:math';

import 'package:material_ui/material_ui.dart';

class JogoDaVelha extends StatefulWidget {
  const new({super.key});

  @override
  State<JogoDaVelha> createState() => _JogoDaVelhaState();
}

class _JogoDaVelhaState extends State<JogoDaVelha> {
  List<String> tabuleiro = List.filled(9, '');
  int rodada = 1;
  int empates = 0;
  String mensagem = 'Sua vez!';
  Timer? inatividade;
  static const linhas = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];
  bool venceu(String simbolo) {
    return linhas.any((l) => l.every((i) => tabuleiro[i] == simbolo));
  }

  void reiniciarInatividade() {
    inatividade?.cancel();
    inatividade = Timer(const Duration(seconds: 15), () {
      setState(() {
        rodada = 1;
        empates = 0;
        tabuleiro = List.filled(9, '');
        mensagem = 'Você ficou parado! Voltando à rodada 1.';
      });
    });
  }

  @override
  void initState() {
    super.initState();
    reiniciarInatividade();
  }

  @override
  void dispose() {
    inatividade?.cancel();
    super.dispose();
  }

  bool acabou() {
    final ganhou = venceu('X');
    final perdeu = venceu('O');
    if (!ganhou && !perdeu && tabuleiro.contains('')) return false;
    inatividade?.cancel();
    if (!ganhou && !perdeu) empates++;
    setState(() {
      if (ganhou) {
        mensagem = 'Você venceu! Alarme desligado.';
      }
      else if (empates == 5) {
        mensagem = '5 empates. Alarme desligado.';
      }
      else if (perdeu) {
        mensagem = 'O robô venceu!';
      }
      else {
        mensagem = 'Empate!';
      }
    });
    if (!ganhou && empates < 5) {
      Future.delayed(const Duration(seconds: 2), novaRodada);
    } else {
      Navigator.pop(context, true);
    }
    return true;
  }

  void novaRodada() {
    if (!mounted) return;
    setState(() {
      rodada++;
      tabuleiro = List.filled(9, '');
      mensagem = 'Sua vez!';
    });
    reiniciarInatividade();
  }

  int? completarLinha(String simbolo) {
    for (final l in linhas) {
      if (l.where((i) => tabuleiro[i] == simbolo).length == 2) {
        for (final i in l) {
          if (tabuleiro[i] == '') return i;
        }
      }
    }
    return null;
  }

  int escolherCasa(List<int> livres) {
    final burrice = rodada - 1;
    if (Random().nextInt(10) < burrice) {
      return livres[Random().nextInt(livres.length)];
    }
    final cantos = [0, 2, 6, 8].where(livres.contains).toList();
    return completarLinha('O') ??
        completarLinha('X') ??
        (livres.contains(4) ? 4 : null) ??
        (cantos.isNotEmpty ? cantos[Random().nextInt(cantos.length)] : null) ??
        livres[Random().nextInt(livres.length)];
  }

  void jogadaDoRobo() {
    List<int> livres = [];
    for (int i = 0; i < 9; i++) {
      if (tabuleiro[i] == '') livres.add(i);
    }
    if (livres.isEmpty) return;

    int casa = escolherCasa(livres);
    setState(() {
      tabuleiro[casa] = 'O';
    });
  }

  void jogar(int i) {
    if (tabuleiro[i] != '' || venceu('X') || venceu('O')) return;
    reiniciarInatividade();
    setState(() {
      tabuleiro[i] = 'X';
    });
    if (acabou()) return;
    jogadaDoRobo();
    acabou();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(title: Text('Empates para desligar: $empates | 5')),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            mensagem,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24),
          ),
        ),
        body: Center(
          child: AspectRatio(
            aspectRatio: 1,
            child: GridView.count(
              crossAxisCount: 3,
              padding: const EdgeInsets.all(16),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: List.generate(9, (i) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => jogar(i),
                  child: Text(tabuleiro[i], style: const TextStyle(fontSize: 48)),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
