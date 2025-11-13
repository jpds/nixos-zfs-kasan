{
  name = "zfs-kasan";

  globalTimeout = 24 * 60 * 60;

  nodes = {
    machine =
      { pkgs, ... }:
      {
        boot.kernelPatches = [
          {
            name = "enable KASAN";
            patch = null;
            extraConfig = ''
              KASAN y
              DEBUG_KMEMLEAK y
              GCOV_KERNEL y
            '';
          }
        ];

        boot.kernelParams = [
          "kasan.fault=report"
        ];

        networking.hostId = "deadbeef";
        boot.zfs.package = pkgs.zfs;
        boot.supportedFilesystems = [ "zfs" ];
      };
  };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    machine.succeed(
      "zpool status",
      "truncate -s 4G /dev/shm/zfs",
      "zpool create -f -o ashift=12 -O canmount=off -O mountpoint=none tank /dev/shm/zfs",
      "zfs create -o canmount=on -o mountpoint=/test tank/test"
    )
  '';
}
