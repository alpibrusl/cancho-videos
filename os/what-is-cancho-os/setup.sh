#!/bin/sh
# Builds cancho-os with cancho and nothing else, and starts it in QEMU with the card demo.sh uses.
#   sh setup.sh build           clones cancho-os and what it is built from, at fixed commits, into $SRC (about a minute after the clones, checks included)
#   sh setup.sh start <dir>     a card, two SSH keys and the kernel running, all in <dir>; its process number is <dir>/pid
# Needs cancho 0.1.2, git, qemu-system-aarch64, mtools and ssh.
set -eu
SRC=${SRC:-${TMPDIR:-/tmp}/cancho-os-video}; PORT=${PORT:-5622}
GRANTS=${GRANTS:-read:WORK write:WORK}; FOLDERS=${FOLDERS:-WORK PRIVATE}     # what the agent's key is lent, and what goes on the card
get() {
  [ -d "$SRC/$1" ] || git clone -q "https://github.com/alpibrusl/$1" "$SRC/$1"
  git -C "$SRC/$1" checkout -q "$2"
}
case $1 in
build)
  [ ! -f "$SRC/done-0.0.118" ] || exit 0
  mkdir -p "$SRC"
  get cancho-os 0a09d70; get cancho 431f76288e9bbcfa361f608e1355b55b2de25523
  get cancho-ssh ea15a1694f1e2a2cc7e77967cc148605f8993c22; get cancho-tools 658b86353d0403945eb5b50984c612633d2cddb0
  get cancho-agent 66ff2c494f4991eaf9ca9b365afdaa2ed0e5df68; get cancho-token 6ca6282711b0cbbdd8464b570b2deec0f5eb6ca0
  cd "$SRC/cancho-os"; ./build.sh; ./authority.sh; touch "$SRC/done-0.0.118" ;;
start)
  cd "$2"
  for k in owner agent; do ssh-keygen -q -t ed25519 -N '' -C '' -f $k; done
  # the card: a FAT disk with two folders, the keys that may come in, and the lines the kernel runs when it starts
  head -c 67108864 /dev/zero > card.img; mformat -i card.img -F ::
  printf 'net up\nnet ssh on\n' > BOOT.TXT
  { echo "owner $(cut -d' ' -f1,2 owner.pub)"; echo "agent $(cut -d' ' -f1,2 agent.pub) $GRANTS the helper"; } > KEYS.TXT
  mcopy -i card.img BOOT.TXT KEYS.TXT ::; for f in $FOLDERS; do mcopy -s -i card.img "$f" ::; done
  for k in owner agent; do
    printf 'Host %s\n HostName 127.0.0.1\n Port %s\n User cancho\n IdentityFile %s/%s\n' $k "$PORT" "$PWD" $k
    printf ' IdentitiesOnly yes\n IdentityAgent none\n BatchMode yes\n StrictHostKeyChecking no\n UserKnownHostsFile /dev/null\n LogLevel ERROR\n ConnectTimeout 20\n'
  done > ssh.conf
  qemu-system-aarch64 -M virt -cpu cortex-a57 -m 3G -global virtio-mmio.force-legacy=false \
    -netdev "user,id=n0,net=10.0.0.0/24,host=10.0.0.1,hostfwd=tcp:127.0.0.1:$PORT-10.0.0.2:22" \
    -device virtio-net-device,netdev=n0 -device virtio-rng-device \
    -drive file=card.img,format=raw,if=none,id=d0 -device virtio-blk-device,drive=d0 \
    -kernel "$SRC/cancho-os/build/kernel-virt.elf" -serial file:console.txt -display none -monitor none < /dev/null > qemu.txt 2>&1 &
  echo $! > pid
  i=0; until ssh -F ssh.conf owner about < /dev/null > /dev/null 2>&1; do i=$((i + 1)); [ $i -lt 30 ] || { cat console.txt qemu.txt >&2; exit 1; }; sleep 1; done ;;
esac
