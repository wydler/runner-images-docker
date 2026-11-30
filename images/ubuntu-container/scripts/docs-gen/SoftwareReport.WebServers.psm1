function Get-ApacheVersion {
    $version = bash -c "apache2 -v | grep -Po 'Apache/(\d+.){2}\d+'" | Get-StringPart -Part 1 -Delimiter "/"
    return [PSCustomObject]@{
        "Name"          = "apache2"
        "Version"       = $version
        "ConfigFile"    = "/etc/apache2/apache2.conf"
        "ServiceStatus" = "Not managed by systemd"
        "ListenPort"    = 80
    }
}

function Get-NginxVersion {
    $version = (dpkg-query --showformat='${Version}' --show nginx).Split('-')[0]
    return [PSCustomObject]@{
        "Name"          = "nginx"
        "Version"       = $version
        "ConfigFile"    = "/etc/nginx/nginx.conf"
        "ServiceStatus" = "Not managed by systemd"
        "ListenPort"    = 80
    }
}

function Build-WebServersTable {
    return @((Get-ApacheVersion), (Get-NginxVersion))
}
