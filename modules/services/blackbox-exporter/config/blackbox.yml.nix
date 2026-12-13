{...}: {
  # TODO: build modules dynamically
  modules = {
    http_2xx = {
      prober = "http";
      timeout = "5s";
      http = {
        follow_redirects = true;
        preferred_ip_protocol = "ip4";
      };
    };
    http_2xx_401 = {
      prober = "http";
      timeout = "5s";
      http = {
        follow_redirects = true;
        preferred_ip_protocol = "ip4";
        valid_status_codes = [ 200 401 ];
      };
    };
    tcp_connect = {
      prober = "tcp";
      timeout = "5s";
    };
  };
}
