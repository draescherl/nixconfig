{
  config,
  hostname,
  inputs,
  ...
}:
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  environment.variables.SOPS_AGE_KEY_CMD = "sudo cat ${config.sops.age.keyFile}";
  sops = {
    defaultSopsFile = ../hosts/${hostname}/secrets.yaml;
    age.keyFile = "/var/lib/sops-nix/key.txt";
  };
}
