{ pkgs, pkgsUnstable, ... }:

{
  home.packages = [
    # Stable's claude-code lags behind releases; track unstable for it.
    pkgsUnstable.claude-code
    # Proton's API rejects old clients ("This version of the app is no longer
    # supported"), and stable lags behind; track unstable.
    pkgsUnstable.proton-vpn
  ] ++ (with pkgs; [
    # Archives
    bzip2
    gzip
    unrar
    unzip
    zip
    xz
    ncompress
    p7zip
    binutils
    zstd

    # CLI tools
    htop
    wget
    screenfetch
    jq
    yq
    killall
    gh
    android-tools
    uv
    ruff
    ty
    openssl
    playerctl

    # Network debugging
    dnsutils    # dig, nslookup, host
    nettools    # netstat, ifconfig, route, arp
    nmap        # port scanning
    traceroute
    whois
    mtr         # combined traceroute + ping
    tcpdump     # packet capture
    iperf3      # bandwidth testing
    lsof        # list open files/sockets

    # Media / Audio / Music
    vlc
    guitarix
    qpwgraph
    ffmpeg
    ardour
    audacity
    jellyfin-desktop
    # tuxguitar lives in packages/tuxguitar/ — it needs a dark-theme wrapper

    # Apps
    discord
    signal-desktop
    chromium
    tor-browser
    gimp
    obsidian
    freetube
    ferdium
    kdePackages.kate
  ]);
}
