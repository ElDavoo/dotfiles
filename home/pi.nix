{
  pkgs,
  lib,
  osConfig,
  ...
}: let
  # il server polystrata-lmcache gira solo su mattone
  full = osConfig.networking.hostName == "mattone";
in {
  home.packages = lib.optionals full [pkgs.pi-coding-agent];

  # models.json (il provider locale, gpu-proxy su 127.0.0.1:8005) è un file normale, non gestito da qui.

  # settings.json resta un file normale perché pi ci scrive da sé (packages, lastChangelogVersion): qui si
  # fondono solo le chiavi gestite, il resto non si tocca.
  # httpIdleTimeoutMs: il modello locale è lento (~5-10 tok/s) e leggere un prompt lungo richiede molti minuti;
  # i 300 s di default possono far chiudere la connessione a pi ("terminated"), all'infinito.  0: nessun timeout.
  home.activation.piSettings = lib.mkIf full (lib.hm.dag.entryAfter ["writeBoundary"] ''
    f="$HOME/.pi/agent/settings.json"
    run mkdir -p "$(dirname "$f")"
    [ -s "$f" ] || echo '{}' > "$f"
    tmp="$(mktemp)"
    ${pkgs.jq}/bin/jq '. + {httpIdleTimeoutMs: 0}' "$f" > "$tmp" && run mv "$tmp" "$f" || rm -f "$tmp"
  '');
}
