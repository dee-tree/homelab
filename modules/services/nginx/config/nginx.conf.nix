{ lib, cfg, derived }:
let
  xrayEnable = cfg.services.xray.enable;
  traefikEnable = cfg.services.traefik.enable;
in
''
events {
    worker_connections 1024;
}

stream {
    map_hash_bucket_size 128;
    map_hash_max_size 4096;

    map $status $bad_status {
        ~^[23]  0;  # Match 2xx and 3xx status codes
        default 1;  # everything else
    }

    log_format basic '[$time_local] $status: $remote_addr | $session_time '
                    'to $ssl_server_name';

    map $ssl_preread_server_name $pass_domains {
        ${if xrayEnable then lib.concatStringsSep "\n" (map (sni: "${sni} reality;") derived.services.xray.maskingSni) else ""}
        # fallthrough to traefik or "deny" if traefik is not enabled
        ${if traefikEnable then "default fallthrough;" else ''default "deny";''}
    }

    ${
      if xrayEnable then
''
        upstream reality {
            server xray:443;
        }
''
      else ""
    }

    ${
      if traefikEnable then
''
      upstream fallthrough {
          server traefik:443;
      }
''
      else ""
    }

    server {
        listen 443      reuseport;
        listen [::]:443 reuseport;
        proxy_pass      $pass_domains;
        ssl_preread     on;
        proxy_protocol  on;

        # if no traefik enabled, deny
        if ($backend = "deny") { return 403; }

        access_log /var/log/nginx/proxy.access.log basic;
        access_log /var/log/nginx/proxy.access.bad.log basic if=$bad_status;
        error_log  /var/log/nginx/proxy.error.log debug;
    }

    set_real_ip_from nginx; # host, container name in this case
} # stream

error_log /var/log/nginx/top-error.log notice;

http {
map $status $bad_status {
    ~^[23]  0;  # Match 2xx and 3xx status codes
    default 1;  # everything else
}

map $http_upgrade $connection_upgrade {
    default upgrade;
    ""      close;
}

map $proxy_protocol_addr $proxy_forwarded_elem {
    ~^[0-9.]+$        "for=$proxy_protocol_addr";
    ~^[0-9A-Fa-f:.]+$ "for=\"[$proxy_protocol_addr]\"";
    default           "for=unknown";
}

map $http_forwarded $proxy_add_forwarded {
    "~^(,[ \\t]*)*([!#$%&'*+.^_`|~0-9A-Za-z-]+=([!#$%&'*+.^_`|~0-9A-Za-z-]+|\"([\\t \\x21\\x23-\\x5B\\x5D-\\x7E\\x80-\\xFF]|\\\\[\\t \\x21-\\x7E\\x80-\\xFF])*\"))?(;([!#$%&'*+.^_`|~0-9A-Za-z-]+=([!#$%&'*+.^_`|~0-9A-Za-z-]+|\"([\\t \\x21\\x23-\\x5B\\x5D-\\x7E\\x80-\\xFF]|\\\\[\\t \\x21-\\x7E\\x80-\\xFF])*\"))?)*([ \\t]*,([ \\t]*([!#$%&'*+.^_`|~0-9A-Za-z-]+=([!#$%&'*+.^_`|~0-9A-Za-z-]+|\"([\\t \\x21\\x23-\\x5B\\x5D-\\x7E\\x80-\\xFF]|\\\\[\\t \\x21-\\x7E\\x80-\\xFF])*\"))?(;([!#$%&'*+.^_`|~0-9A-Za-z-]+=([!#$%&'*+.^_`|~0-9A-Za-z-]+|\"([\\t \\x21\\x23-\\x5B\\x5D-\\x7E\\x80-\\xFF]|\\\\[\\t \\x21-\\x7E\\x80-\\xFF])*\"))?)*)?)*$" "$http_forwarded, $proxy_forwarded_elem";
    default "$proxy_forwarded_elem";
}

log_format proxied '[$time_local] $status: $proxy_protocol_addr ($remote_user) - with remote_addr $remote_addr '
                    'to $ssl_server_name at "$request", $body_bytes_sent bytes '
                    '"$http_referer" "$http_user_agent"';

access_log /var/log/nginx/top-access.log proxied;
access_log /var/log/nginx/top-access.bad.log proxied if=$bad_status;

proxy_set_header X-Real-IP       $proxy_protocol_addr;
proxy_set_header X-Forwarded-For $proxy_protocol_addr;

add_header Content-Security-Policy upgrade-insecure-requests;

server_tokens off;

geo $private_net_access {
    default 0;
    # 192.168.2.0/24 1; # your IP / net
}

# increase cache to store more sessions
ssl_session_cache   shared:SSL:10m;
ssl_session_timeout 1h;

server {
    listen 80 default_server;

    location / {
        return 301 https://$host$request_uri;
    }
}

# server {
#     listen 50124 default_server;

#     location /TODO/ {
#         alias /etc/xray/subscriptions/configs/;
#         auth_basic "Protected area";
#         auth_basic_user_file /etc/xray/subscriptions/auth/users.htpasswd;
#     }
# }

} # http
''
