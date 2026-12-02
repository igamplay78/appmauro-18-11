<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Document</title>
</head>
<body>
    <form action="salva_usuario.php" method="post">
        <label for="">Nome:</label>
        <input type="text" name="nome"><br>
        <label for="">E-mail:</label>
        <input type="email" name="email"><br>
        <label for="">Senha:</label>
        <input type="password" name="senha"><br>
        <label for="">Perfil:</label>
        <select name="perfil">
            <option value="1">Produtor</option>
            <option value="2">Vendedor</option>
        </select><br>
        <input type="submit">
    </form>
</body>
</html>
