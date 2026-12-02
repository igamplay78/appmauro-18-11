<?php
header('Content-Type: application/json');

try {
    include 'conexao.php';
    $geradas = $conexao->query("SELECT COALESCE(SUM(quantidade), 0) FROM producoes")->fetchColumn();
    $vendidas = $conexao->query("SELECT COALESCE(SUM(quantidade), 0) FROM vendas")->fetchColumn();
    $comissao = $conexao->query("SELECT comissao FROM configuracao WHERE id = 1")->fetchColumn();
    $lucro = $conexao->query("SELECT COALESCE(SUM(quantidade * valor_unitario * comissao / 100), 0) FROM vendas WHERE DATE_FORMAT(data, '%Y-%m') = DATE_FORMAT(NOW(), '%Y-%m')")->fetchColumn();

    echo json_encode([
        "geradas" => (int) $geradas,
        "vendidas" => (int) $vendidas,
        "comissao" => (float) $comissao,
        "lucro" => (float) $lucro
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao buscar resumo!"]);
}
?>
