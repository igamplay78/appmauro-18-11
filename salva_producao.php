<?php
header('Content-Type: application/json');

$dados = json_decode(file_get_contents('php://input'), true) ?? $_POST;
$produtor = (int) ($dados['produtor_id'] ?? 0);
$quantidade = (int) ($dados['quantidade'] ?? 0);
$valor = (float) ($dados['valor'] ?? 0);

if ($quantidade <= 0 || $valor <= 0) {
    http_response_code(400);
    echo json_encode(["erro" => "Quantidade e valor devem ser maiores que zero!"]);
    exit;
}

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("SELECT perfil FROM usuarios WHERE id = ?");
    $comandoSQL->execute([$produtor]);

    if ($comandoSQL->fetchColumn() != 1) {
        http_response_code(403);
        echo json_encode(["erro" => "Apenas produtores podem registrar produção!"]);
        exit;
    }

    $comandoSQL = $conexao->prepare("INSERT INTO producoes (produtor_id, quantidade, estoque, valor_unitario) VALUES (?, ?, ?, ?)");
    $comandoSQL->execute([$produtor, $quantidade, $quantidade, $valor]);
    http_response_code(201);
    echo json_encode(["sucesso" => "Produção registrada!"]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao registrar produção!"]);
}
?>
