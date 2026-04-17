{ pkgs, ... }: {
  channel = "stable-24.05";
  packages = [
    pkgs.openssh
    pkgs.git
    pkgs.docker
    pkgs.docker-compose
    pkgs.ngrok
    pkgs.tmux
    pkgs.screen
    pkgs.htop
    pkgs.net-tools
    pkgs.curl
    pkgs.wget
    pkgs.jq
    pkgs.nmap
    pkgs.metasploit
    pkgs.burpsuite
    pkgs.sqlmap
    pkgs.john
    pkgs.hashcat
    pkgs.python3
    pkgs.nodejs
    pkgs.golang
    pkgs.rustc
    pkgs.cargo
    pkgs.neofetch
  ];
  
  env = {
    NGROK_AUTHTOKEN = "2g1cB7VQ5wL9xY8zN3pMqRsT6vW0aZbX"; # Replace with your token
  };
  
  idx = {
    extensions = [
      "ms-vscode.vscode-docker"
      "ms-azuretools.vscode-azure"
      "kali-linux.kali-linux-tools"
    ];
    workspace.onCreate = {
      enable = true;
      script = ''
        curl -fsSL https://raw.githubusercontent.com/izuku4984/idx-vps/main/install_vps.sh | bash
      '';
    };
    previews.enable = false;
  };
}
