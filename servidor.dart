import 'dart:convert';

import 'package:http/http.dart' as http;

const servidor = 'http://10.106.76.18:8080';

const cabecalho = <String, String>{
  'Content-Type': 'application/json; charset=UTF-8'
};

String erroDe(http.Response resposta) {
  try {
    return '${jsonDecode(resposta.body)['erro']}';
  } catch (e) {
    return 'Falha ao falar com o servidor.';
  }
}

String textoDoErro(Object? erro) {
  return '$erro'.replaceFirst('Exception: ', '');
}

String reais(double valor) {
  return 'R\$ ${valor.toStringAsFixed(2)}';
}

double? leNumero(String texto) {
  return double.tryParse(texto.replaceAll(',', '.'));
}
