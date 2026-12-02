import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'gerente.dart';
import 'produtor.dart';
import 'servidor.dart';
import 'vendedor.dart';

Future<Usuario> cadastroUsuario(
    String nome, String email, String senha, int perfil) async {
  final resposta = await http.post(
    Uri.parse('$servidor/salva_usuario.php'),
    body: jsonEncode({
      'nome': nome,
      'email': email,
      'senha': senha,
      'perfil': perfil,
    }),
    headers: cabecalho,
  );

  if (resposta.statusCode == 200 || resposta.statusCode == 201) {
    return Usuario.fromJson(jsonDecode(resposta.body) as Map<String, dynamic>);
  } else {
    throw Exception(erroDe(resposta));
  }
}

Future<Usuario> loginUsuario(String email, String senha) async {
  final resposta = await http.post(
    Uri.parse('$servidor/login.php'),
    body: jsonEncode({'email': email, 'senha': senha}),
    headers: cabecalho,
  );

  if (resposta.statusCode == 200) {
    final usuario =
        Usuario.fromJson(jsonDecode(resposta.body) as Map<String, dynamic>);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('id', usuario.id);
    await prefs.setString('nome', usuario.nome);
    await prefs.setString('email', usuario.email);
    await prefs.setInt('perfil', usuario.perfil);
    return usuario;
  } else {
    throw Exception(erroDe(resposta));
  }
}

Future<Usuario?> usuarioSalvo() async {
  final prefs = await SharedPreferences.getInstance();
  final id = prefs.getInt('id');
  final nome = prefs.getString('nome');
  final email = prefs.getString('email');
  final perfil = prefs.getInt('perfil');
  if (id == null || nome == null || email == null || perfil == null) {
    return null;
  }
  return Usuario(id: id, nome: nome, email: email, perfil: perfil);
}

Future<void> sair(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  if (!context.mounted) return;
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => const Inicio()),
  );
}

void abrePerfil(BuildContext context, Usuario usuario) {
  Widget tela;
  if (usuario.perfil == 1) {
    tela = Produtor(usuario: usuario);
  } else if (usuario.perfil == 2) {
    tela = Vendedor(usuario: usuario);
  } else {
    tela = Gerente(usuario: usuario);
  }
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => tela),
  );
}

class Usuario {
  final int id;
  final String nome;
  final String email;
  final int perfil;

  const Usuario(
      {required this.id,
      required this.nome,
      required this.email,
      required this.perfil});

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': int id,
        'nome': String nome,
        'email': String email,
        'perfil': int perfil
      } =>
        Usuario(
          id: id,
          nome: nome,
          email: email,
          perfil: perfil,
        ),
      _ => throw const FormatException('Falha no carregamento...'),
    };
  }
}

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Trufas',
      home: Inicio(),
    );
  }
}

class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  final TextEditingController nomeController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();
  int perfil = 1;
  Future<Usuario>? usuarioFuturo;
  String mensagem = '';

  @override
  void initState() {
    super.initState();
    usuarioSalvo().then((usuario) {
      if (usuario != null && mounted) {
        abrePerfil(context, usuario);
      }
    });
  }

  @override
  void dispose() {
    nomeController.dispose();
    emailController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login ou cadastro')),
      body: ListView(
        children: <Widget>[
          TextField(
            controller: nomeController,
            decoration: const InputDecoration(hintText: 'Nome (só no cadastro)'),
          ),
          TextField(
            controller: emailController,
            decoration: const InputDecoration(hintText: 'Email'),
          ),
          TextField(
            controller: senhaController,
            obscureText: true,
            decoration: const InputDecoration(hintText: 'Senha'),
          ),
          DropdownButton<int>(
            value: perfil,
            items: const [
              DropdownMenuItem(value: 1, child: Text('Produtor')),
              DropdownMenuItem(value: 2, child: Text('Vendedor')),
            ],
            onChanged: (valor) => setState(() => perfil = valor!),
          ),
          ElevatedButton(
            onPressed: () async {
              if (emailController.text.isEmpty || senhaController.text.isEmpty) {
                setState(() => mensagem = 'Digite o email e a senha.');
                return;
              }
              try {
                final usuario = await loginUsuario(
                    emailController.text, senhaController.text);
                if (!context.mounted) return;
                abrePerfil(context, usuario);
              } catch (e) {
                setState(() => mensagem = textoDoErro(e));
              }
            },
            child: const Text('Entrar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nomeController.text.isEmpty ||
                  emailController.text.isEmpty ||
                  senhaController.text.isEmpty) {
                setState(() => mensagem = 'Preencha nome, email e senha.');
                return;
              }
              setState(() {
                mensagem = '';
                usuarioFuturo = cadastroUsuario(
                    nomeController.text,
                    emailController.text,
                    senhaController.text,
                    perfil);
              });
            },
            child: const Text('Cadastrar'),
          ),
          Text(mensagem),
          if (usuarioFuturo != null)
            FutureBuilder<Usuario>(
              future: usuarioFuturo,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(
                      'Usuário ${snapshot.data!.nome} cadastrado! Agora é só entrar.');
                } else if (snapshot.hasError) {
                  return Text(textoDoErro(snapshot.error));
                }
                return const Text('Cadastrando...');
              },
            ),
        ],
      ),
    );
  }
}
