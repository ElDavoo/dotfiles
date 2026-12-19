{pkgs, ...}: {
  # Ogni volta che si attiva la connessione SFR, porta su il tunnel WireGuard
  # "wgcf" (Cloudflare WARP). NM non accetta profili wireguard come
  # "secondaries" della connessione Wi-Fi, quindi lo fa uno script di dispatch.
  # Il profilo "wgcf" sta in /etc/NetworkManager/system-connections (contiene la
  # chiave privata: non va nel repo).
  networking.networkmanager.dispatcherScripts = [
    {
      type = "basic";
      source = pkgs.writeShellScript "wgcf-on-sfr" ''
        # NM passa l'interfaccia in $1 e l'evento in $2; il nome della connessione è in $CONNECTION_ID
        if [ "$CONNECTION_ID" = "SFR_4302" ] && [ "$2" = "up" ]; then
          ${pkgs.networkmanager}/bin/nmcli connection up id wgcf
        fi
      '';
    }
  ];
}
