import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'main.dart';
import 'servidor.dart';

Future<double> buscaComissao() async {
  final resposta = await http.get(Uri.parse('$servidor/busca_comissao.php'));

  if (resposta.statusCode == 200) {
    return (jsonDecode(resposta.body)['comissao'] as num).toDouble();
  } else {
    throw Exception(erroDe(resposta));
  }
}

Future<String> registraProducao(int produtor, int quantidade, double valor) async {
  final resposta = await http.post(
    Uri.parse('$servidor/salva_producao.php'),
    body: jsonEncode({
      'produtor_id': produtor,
      'quantidade': quantidade,
      'valor': valor,
    }),
    headers: cabecalho,
  );

  if (resposta.statusCode == 200 || resposta.statusCode == 201) {
    return '${jsonDecode(resposta.body)['sucesso']}';
  } else {
    throw Exception(erroDe(resposta));
  }
}

class Produtor extends StatefulWidget {
  final Usuario usuario;

  const Produtor({super.key, required this.usuario});

  @override
  State<Produtor> createState() => _ProdutorState();
}

class _ProdutorState extends State<Produtor> {
  final TextEditingController quantidadeController = TextEditingController();
  final TextEditingController valorController = TextEditingController();
  late Future<double> comissaoFuturo;
  Future<String>? producaoFuturo;

  @override
  void initState() {
    super.initState();
    comissaoFuturo = buscaComissao();
  }

  @override
  void dispose() {
    quantidadeController.dispose();
    valorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quantidade = int.tryParse(quantidadeController.text);
    final valor = leNumero(valorController.text);
    final total = (valor ?? 0) * (quantidade ?? 0);

    return Scaffold(
      appBar: AppBar(
        title: Text('Produtor: ${widget.usuario.nome}'),
        actions: [
          TextButton(onPressed: () => sair(context), child: const Text('Sair')),
        ],
      ),
      body: ListView(
        children: <Widget>[
          TextField(
            controller: quantidadeController,
            decoration: const InputDecoration(hintText: 'Quantidade de trufas'),
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            controller: valorController,
            decoration: const InputDecoration(hintText: 'Valor unitário'),
            onChanged: (_) => setState(() {}),
          ),
          FutureBuilder<double>(
            future: comissaoFuturo,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final comissao = snapshot.data!;
                return Column(
                  children: [
                    Text('Comissão atual: ${comissao.toStringAsFixed(2)}%'),
                    Text('Total antes da comissão: ${reais(total)}'),
                    Text('Total depois da comissão: ${reais(total - total * comissao / 100)}'),
                  ],
                );
              } else if (snapshot.hasError) {
                return Text(textoDoErro(snapshot.error));
              }
              return const Text('Carregando comissão...');
            },
          ),
          ElevatedButton(
            onPressed: () {
              if (quantidade == null || quantidade <= 0 || valor == null || valor <= 0) {
                setState(() {
                  producaoFuturo = Future.error('Digite a quantidade e o valor unitário.');
                });
                return;
              }
              setState(() {
                producaoFuturo = registraProducao(widget.usuario.id, quantidade, valor);
                quantidadeController.clear();
                valorController.clear();
              });
            },
            child: const Text('Registrar produção'),
          ),
          if (producaoFuturo != null)
            FutureBuilder<String>(
              future: producaoFuturo,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(snapshot.data!);
                } else if (snapshot.hasError) {
                  return Text(textoDoErro(snapshot.error));
                }
                return const Text('Registrando...');
              },
            ),
        ],
      ),
    );
  }
}
