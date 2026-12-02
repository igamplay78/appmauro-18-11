<?php
header('Content-Type: application/json');

try {
    include 'conexao.php';
    $producoes = $conexao->query("SELECT p.id, u.nome AS produtor, p.estoque, p.valor_unitario FROM producoes p JOIN usuarios u ON u.id = p.produtor_id WHERE p.estoque > 0 ORDER BY p.id");

    $lista = [];
    while ($p = $producoes->fetch(PDO::FETCH_ASSOC)) {
        $lista[] = [
            "id" => (int) $p['id'],
            "produtor" => $p['produtor'],
            "estoque" => (int) $p['estoque'],
            "valor" => (float) $p['valor_unitario']
        ];
    }

    echo json_encode($lista);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao buscar produções!"]);
}
?>
