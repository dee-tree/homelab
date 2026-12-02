{ hostConfig, scfg, lib, ... }: {
  base-url = "https://${scfg.subdomain}.${hostConfig.domain}";
  listen-http = ":2586";
  behind-proxy = true;
  cache-file = "/var/lib/ntfy/cache.db";
  cache-duration = "12h";
  auth-file = "/var/lib/ntfy/auth.db";
  auth-default-access = "deny-all";
  enable-login = true;
  auth-access = [
    "alertmanager:homelab-*:wo"
    "flamingo:homelab-*:ro"
  ];
}
