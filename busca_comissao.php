<?php
header('Content-Type: application/json');

try {
    include 'conexao.php';
    $comissao = $conexao->query("SELECT comissao FROM configuracao WHERE id = 1")->fetchColumn();
    echo json_encode(["comissao" => (float) $comissao]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao buscar comissão!"]);
}
?>
