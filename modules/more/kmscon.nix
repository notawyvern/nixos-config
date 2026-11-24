{
  flake.nixosModules.kmscon = {
    services.kmscon = {
      enable = true;
      useXkbConfig = true;
    };
  };
}
