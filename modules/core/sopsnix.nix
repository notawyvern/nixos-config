{ self, inputs, ... }:
{
  flake.nixosModules.sopsnix = {
    imports = [ inputs.sops-nix.nixosModules.sops ];
    sops = {
      secrets.user_password.neededForUsers = true;
      defaultSopsFile = "${self.outPath}/secrets/secrets.yaml";
      age.keyFile = "/var/lib/sops-nix/key.txt";
    };
  };
}
