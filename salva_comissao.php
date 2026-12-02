<?php
header('Content-Type: application/json');

$dados = json_decode(file_get_contents('php://input'), true) ?? $_POST;
$gerente = (int) ($dados['gerente_id'] ?? 0);
$comissao = (float) ($dados['comissao'] ?? -1);

if ($comissao < 0 || $comissao > 100) {
    http_response_code(400);
    echo json_encode(["erro" => "A comissão deve ficar entre 0 e 100!"]);
    exit;
}

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("SELECT perfil FROM usuarios WHERE id = ?");
    $comandoSQL->execute([$gerente]);

    if ($comandoSQL->fetchColumn() != 3) {
        http_response_code(403);
        echo json_encode(["erro" => "Apenas o gerente pode mudar a comissão!"]);
        exit;
    }

    $comandoSQL = $conexao->prepare("UPDATE configuracao SET comissao = ? WHERE id = 1");
    $comandoSQL->execute([$comissao]);
    echo json_encode(["sucesso" => "Comissão alterada para $comissao%!"]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao salvar comissão!"]);
}
?>
