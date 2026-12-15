"""Relocate the pinned UniVPN binaries' NUL-terminated paths."""

from pathlib import Path


ORIGINAL = b"/usr/local/UniVPN"
ALTERNATE = b"/opt/apps/cn.com.huawei-security-commercial-alliance.univpn/files"
RUNTIME = b"/run/univpn"
INSTALL_PATHS = {
  "UniVPN": {b"": 1, b"/certinfo.txt": 1, b"/image": 1, b"/certificate": 1},
  "promote/UniVPNPromoteService": {b"": 2},
  "serviceclient/UniVPNCS": {b"": 3, b"/certificate": 1},
}
COMMANDS = {
  "UniVPN": (
    b"/usr/bin/pgrep %s > /dev/null",
    b"/usr/bin/ps -efww|grep -w '[U]niVPNPromoteService'|"
    b"awk '{print $2}'|xargs kill -9 2>/dev/null",
  ),
  "serviceclient/UniVPNCS": (b'/usr/bin/killall "%s"',),
}


def replace_string(data, original, replacement, expected_count=1):
  original += b"\0"
  if len(replacement) >= len(original) or data.count(original) != expected_count:
    raise ValueError(f"Unexpected UniVPN binary string: {original[:-1]!r}")
  return data.replace(original, replacement.ljust(len(original), b"\0"))


def relocate_paths(data, prefix, paths):
  for suffix, count in paths.items():
    data = replace_string(data, prefix + suffix, RUNTIME + suffix, count)
  if prefix in data:
    raise ValueError(f"Unrelocated UniVPN installation path: {prefix!r}")
  return data


for name, paths in INSTALL_PATHS.items():
  binary = Path(name)
  data = binary.read_bytes()
  if not data.startswith(b"\x7fELF"):
    raise ValueError(f"{name} is not an ELF file")
  data = relocate_paths(data, ORIGINAL, paths)
  if name == "serviceclient/UniVPNCS":
    data = relocate_paths(
      data, ALTERNATE, {b"": 1, b"/serviceclient": 4, b"/certificate": 2, b"/certinfo.txt": 1}
    )
  for command in COMMANDS.get(name, ()):
    data = replace_string(data, command, command.removeprefix(b"/usr/bin/"))
  binary.write_bytes(data)
