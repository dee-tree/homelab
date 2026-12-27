rec {
  inbound = {
    vless = "in-vless";
    wireguard = "in-wg";
  };
  outbound = {
    direct = "out-direct";
    block = "out-block";
    vless-hub = "out-vless-hub";
    vless-deedaddy = "out-vless-deedaddy";
    wireguard = "out-wg";
  };
}
