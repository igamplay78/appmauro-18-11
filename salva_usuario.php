<?php
header('Content-Type: application/json');

$dados = json_decode(file_get_contents('php://input'), true) ?? $_POST;
$nome = $dados['nome'] ?? '';
$email = $dados['email'] ?? '';
$senha = $dados['senha'] ?? '';
$perfil = (int) ($dados['perfil'] ?? 0);

if ($nome == '' || $email == '' || $senha == '') {
    http_response_code(400);
    echo json_encode(["erro" => "Preencha os dados!"]);
    exit;
}

if ($perfil != 1 && $perfil != 2) {
    http_response_code(400);
    echo json_encode(["erro" => "Perfil deve ser produtor ou vendedor!"]);
    exit;
}

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("INSERT INTO usuarios (nome, senha, email, perfil) VALUES (?, ?, ?, ?)");
    $comandoSQL->execute([$nome, password_hash($senha, PASSWORD_DEFAULT), $email, $perfil]);
    http_response_code(201);
    echo json_encode([
        "id" => (int) $conexao->lastInsertId(),
        "nome" => $nome,
        "email" => $email,
        "perfil" => $perfil
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao cadastrar! Esse e-mail já pode estar em uso."]);
}
?>
