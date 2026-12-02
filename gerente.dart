import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'main.dart';
import 'servidor.dart';

class Resumo {
  final int geradas;
  final int vendidas;
  final double comissao;
  final double lucro;

  const Resumo(
      {required this.geradas,
      required this.vendidas,
      required this.comissao,
      required this.lucro});

  factory Resumo.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'geradas': int geradas,
        'vendidas': int vendidas,
        'comissao': num comissao,
        'lucro': num lucro
      } =>
        Resumo(
          geradas: geradas,
          vendidas: vendidas,
          comissao: comissao.toDouble(),
          lucro: lucro.toDouble(),
        ),
      _ => throw const FormatException('Falha no carregamento...'),
    };
  }
}

Future<Resumo> buscaResumo() async {
  final resposta = await http.get(Uri.parse('$servidor/resumo.php'));

  if (resposta.statusCode == 200) {
    return Resumo.fromJson(jsonDecode(resposta.body) as Map<String, dynamic>);
  } else {
    throw Exception(erroDe(resposta));
  }
}

Future<String> salvaComissao(int gerente, double comissao) async {
  final resposta = await http.post(
    Uri.parse('$servidor/salva_comissao.php'),
    body: jsonEncode({'gerente_id': gerente, 'comissao': comissao}),
    headers: cabecalho,
  );

  if (resposta.statusCode == 200) {
    return '${jsonDecode(resposta.body)['sucesso']}';
  } else {
    throw Exception(erroDe(resposta));
  }
}

class Gerente extends StatefulWidget {
  final Usuario usuario;

  const Gerente({super.key, required this.usuario});

  @override
  State<Gerente> createState() => _GerenteState();
}

class _GerenteState extends State<Gerente> {
  final TextEditingController comissaoController = TextEditingController();
  late Future<Resumo> resumoFuturo;
  String mensagem = '';

  @override
  void initState() {
    super.initState();
    resumoFuturo = buscaResumo();
  }

  @override
  void dispose() {
    comissaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gerente: ${widget.usuario.nome}'),
        actions: [
          TextButton(onPressed: () => sair(context), child: const Text('Sair')),
        ],
      ),
      body: ListView(
        children: <Widget>[
          FutureBuilder<Resumo>(
            future: resumoFuturo,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final r = snapshot.data!;
                return Column(
                  children: [
                    Text('Trufas geradas: ${r.geradas}'),
                    Text('Trufas vendidas: ${r.vendidas}'),
                    Text('Comissão atual: ${r.comissao.toStringAsFixed(2)}%'),
                    Text('Lucro da empresa no mês: ${reais(r.lucro)}'),
                  ],
                );
              } else if (snapshot.hasError) {
                return Text(textoDoErro(snapshot.error));
              }
              return const Text('Carregando...');
            },
          ),
          TextField(
            controller: comissaoController,
            decoration: const InputDecoration(hintText: 'Nova comissão (%)'),
          ),
          ElevatedButton(
            onPressed: () async {
              final comissao = leNumero(comissaoController.text);
              if (comissao == null) {
                setState(() => mensagem = 'Digite a nova comissão.');
                return;
              }
              try {
                final resposta = await salvaComissao(widget.usuario.id, comissao);
                comissaoController.clear();
                setState(() {
                  mensagem = resposta;
                  resumoFuturo = buscaResumo();
                });
              } catch (e) {
                setState(() => mensagem = textoDoErro(e));
              }
            },
            child: const Text('Salvar comissão'),
          ),
          Text(mensagem),
        ],
      ),
    );
  }
}
