function Get-PostgreSqlVersion {
    return psql --version | Get-StringPart -Part 2
}

function Get-SqliteVersion {
    return sqlite3 --version | Get-StringPart -Part 0
}

function Get-MySQLVersion {
    return mysqld --version | Get-StringPart -Part 2
}

function Get-SQLCmdVersion {
    return sqlcmd -? | Select-String -Pattern "Version" | Get-StringPart -Part 1
}

function Get-SqlPackageVersion {
    return sqlpackage /version
}

function Build-PostgreSqlSection {
    $node = [HeaderNode]::new("PostgreSQL")
    $node.AddToolVersion("PostgreSQL", $(Get-PostgreSqlVersion))
    $node.AddNote("User: postgres`nPostgreSQL is not started automatically in the container.")
    return $node
}

function Build-MySQLSection {
    $node = [HeaderNode]::new("MySQL")
    $node.AddToolVersion("MySQL", $(Get-MySQLVersion))
    $node.AddNote("User: root`nPassword: root`nMySQL is not started automatically in the container.")
    return $node
}

function Build-MSSQLToolsSection {
    $node = [HeaderNode]::new("MS SQL")
    $node.AddToolVersion("sqlcmd", $(Get-SQLCmdVersion))
    $node.AddToolVersion("SqlPackage", $(Get-SqlPackageVersion))
    return $node
}
