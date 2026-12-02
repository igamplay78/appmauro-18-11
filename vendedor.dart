import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'main.dart';
import 'servidor.dart';

class Producao {
  final int id;
  final String produtor;
  final int estoque;
  final double valor;

  const Producao(
      {required this.id,
      required this.produtor,
      required this.estoque,
      required this.valor});

  factory Producao.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': int id,
        'produtor': String produtor,
        'estoque': int estoque,
        'valor': num valor
      } =>
        Producao(
          id: id,
          produtor: produtor,
          estoque: estoque,
          valor: valor.toDouble(),
        ),
      _ => throw const FormatException('Falha no carregamento...'),
    };
  }
}

class Compra {
  final int quantidade;
  final double total;
  final double comissao;
  final double valorComissao;

  const Compra(
      {required this.quantidade,
      required this.total,
      required this.comissao,
      required this.valorComissao});

  factory Compra.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'quantidade': int quantidade,
        'total': num total,
        'comissao': num comissao,
        'valor_comissao': num valorComissao
      } =>
        Compra(
          quantidade: quantidade,
          total: total.toDouble(),
          comissao: comissao.toDouble(),
          valorComissao: valorComissao.toDouble(),
        ),
      _ => throw const FormatException('Falha no carregamento...'),
    };
  }
}

Future<List<Producao>> buscaProducoes() async {
  final resposta = await http.get(Uri.parse('$servidor/lista_producoes.php'));

  if (resposta.statusCode == 200) {
    final lista = jsonDecode(resposta.body) as List;
    return lista
        .map((e) => Producao.fromJson(e as Map<String, dynamic>))
        .toList();
  } else {
    throw Exception(erroDe(resposta));
  }
}

Future<Compra> compraTrufas(int vendedor, int producao, int quantidade) async {
  final resposta = await http.post(
    Uri.parse('$servidor/compra.php'),
    body: jsonEncode({
      'vendedor_id': vendedor,
      'producao_id': producao,
      'quantidade': quantidade,
    }),
    headers: cabecalho,
  );

  if (resposta.statusCode == 200 || resposta.statusCode == 201) {
    return Compra.fromJson(jsonDecode(resposta.body) as Map<String, dynamic>);
  } else {
    throw Exception(erroDe(resposta));
  }
}

class Vendedor extends StatefulWidget {
  final Usuario usuario;

  const Vendedor({super.key, required this.usuario});

  @override
  State<Vendedor> createState() => _VendedorState();
}

class _VendedorState extends State<Vendedor> {
  late Future<List<Producao>> producoesFuturo;
  final Map<int, TextEditingController> quantidadeControllers = {};
  List<String> dadosCompra = [];

  @override
  void initState() {
    super.initState();
    producoesFuturo = buscaProducoes();
  }

  @override
  void dispose() {
    for (var controller in quantidadeControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController controllerDa(Producao p) {
    return quantidadeControllers.putIfAbsent(p.id, () => TextEditingController());
  }

  Future<void> comprar(List<Producao> producoes) async {
    final linhas = <String>[];
    double total = 0;
    double totalComissao = 0;

    for (var p in producoes) {
      final quantidade = int.tryParse(controllerDa(p).text);
      if (quantidade == null || quantidade <= 0) continue;
      try {
        final compra = await compraTrufas(widget.usuario.id, p.id, quantidade);
        total += compra.total;
        totalComissao += compra.valorComissao;
        linhas.add('${p.produtor}: ${compra.quantidade} x ${reais(p.valor)} = '
            '${reais(compra.total)} (comissão ${compra.comissao.toStringAsFixed(2)}%: '
            '${reais(compra.valorComissao)})');
      } catch (e) {
        linhas.add('${p.produtor}: ${textoDoErro(e)}');
      }
      controllerDa(p).clear();
    }

    if (linhas.isEmpty) {
      linhas.add('Digite quantas trufas quer comprar.');
    } else {
      linhas.add('Total: ${reais(total)} (comissão aplicada: ${reais(totalComissao)})');
    }

    setState(() {
      dadosCompra = linhas;
      producoesFuturo = buscaProducoes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Vendedor: ${widget.usuario.nome}'),
        actions: [
          TextButton(onPressed: () => sair(context), child: const Text('Sair')),
        ],
      ),
      body: FutureBuilder<List<Producao>>(
        future: producoesFuturo,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text(textoDoErro(snapshot.error));
          } else if (!snapshot.hasData) {
            return const Text('Carregando produções...');
          }
          final producoes = snapshot.data!;
          return ListView(
            children: <Widget>[
              Text(producoes.isEmpty
                  ? 'Nenhuma produção disponível.'
                  : 'Produções disponíveis:'),
              for (var p in producoes)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                          '${p.produtor} - estoque: ${p.estoque} - ${reais(p.valor)}'),
                    ),
                    SizedBox(
                      width: 80,
                      child: TextField(
                        controller: controllerDa(p),
                        decoration: const InputDecoration(hintText: 'Qtd'),
                      ),
                    ),
                  ],
                ),
              ElevatedButton(
                onPressed: () => comprar(producoes),
                child: const Text('Comprar'),
              ),
              for (var linha in dadosCompra) Text(linha),
            ],
          );
        },
      ),
    );
  }
}
