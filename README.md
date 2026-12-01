# OpenWrt for ipTIME A3004NS-M

ipTIME A3004NS-M용 OpenWrt 빌드. 공식 OpenWrt 정식판에 아직 합쳐지지 않은 A3004NS-M 지원 PR([openwrt/openwrt#24707](https://github.com/openwrt/openwrt/pull/24707))을 얹어서 빌드함.

[English below](#english)

| 항목 | 내용 |
|---|---|
| SoC | MediaTek MT7621A |
| RAM / Flash | 256 MiB / 16 MiB SPI NOR |
| Wi-Fi | MediaTek MT7615D (2.4 GHz + 5 GHz 동시, DBDC) |
| 유선 | 1GbE × 5 (LAN 4 + WAN) |
| USB | USB 3.0 × 1 |

> **주의:** 공식 OpenWrt 아님. 펌웨어 교체 중 기기가 망가질 수 있고 책임은 본인에게 있음. 아래 복구 방법부터 확인할 것.

## 실제로 확인한 것 (2026-12-01, OpenWrt 25.12.6)

- 순정 펌웨어 **16.00.8**에서 initramfs 업로드 → OpenWrt 부팅 → sysupgrade 영구 설치
- 2.4 GHz와 5 GHz **동시 동작**: 5 GHz 단말이 VHT80 2×2, 866.7 Mbit/s로 연결됨
- LAN 1~4, WAN 링크(1 Gbps). WAN 포트를 LAN 브리지에 넣어 허브로도 사용
- 재부팅 뒤 설정 유지(jffs2 오버레이, 남는 공간 약 7.5 MiB)

확인하지 않은 것: USB, WPS 버튼, 순정으로 되돌리기. USB와 버튼은 PR 작성자가 확인함.

## 받기

[Releases](../../releases)에 있음.

| 파일 | 용도 |
|---|---|
| `a3004nm_openwrt-<버전>-initramfs_99_999.bin` | **처음 설치용.** 순정 웹 화면에서 올림 |
| `openwrt-<버전>-iptime_a3004ns-m-initramfs-kernel.bin` | 위와 같은 이미지(원래 이름) |
| `openwrt-<버전>-iptime_a3004ns-m-squashfs-sysupgrade.bin` | **영구 설치·업데이트용** |
| `sha256sums` | 체크섬 |

기본 설정은 OpenWrt 기본값 그대로: 주소 192.168.1.1, DHCP 서버 켜짐, root 비밀번호 없음, Wi-Fi 꺼짐.

## 설치

자세한 순서(초보자용)는 [Releases](../../releases) 페이지의 설치 안내 참고.

1. **initramfs 올리기**
   - 순정 웹 화면 → 펌웨어 업그레이드 → 수동 업그레이드에서 `a3004nm_openwrt-...-initramfs_99_999.bin` 업로드.
     순정 화면은 파일 이름에서 버전(`_NN_NNN`)을 읽어 낮거나 없으면 거부함. 그래서 파일 이름에 `_99_999`를 붙여 둠(순정 화면 코드 기준).
   - 또는 `scripts/flash-stock.sh <공유기 IP> <관리자 ID> <이미지>` 사용. 순정 화면이 부르는 API를 그대로 호출하며 16.00.8에서 확인함.
2. 2분쯤 뒤 OpenWrt가 192.168.1.1로 뜸. 이때 DHCP 서버가 켜지므로 기존 망에서 빼고 PC를 LAN 포트에 바로 연결할 것.
3. initramfs는 RAM에서 돌아서 설정이 저장되지 않음. 바로 sysupgrade 이미지를 올릴 것.
   - LuCI의 System → Backup / Flash Firmware에서 **"설정 유지" 해제** 후 sysupgrade 이미지 업로드
   - 또는 SSH로 `sysupgrade -n /tmp/openwrt-...-squashfs-sysupgrade.bin` 실행
   - 이후 버전 업데이트는 설정 유지(`sysupgrade` 기본값)로 해도 됨

설치 뒤에는 부트로더와 무선 보정값 구역을 백업해 둘 것. OpenWrt는 이 구역을 읽기 전용으로 두지만 기기마다 하나뿐인 값임.

```sh
for n in 0 1 2; do cat /dev/mtd$n > /tmp/mtd$n.bin; done   # u-boot, config, factory
```

## 복구

- **OpenWrt → 순정:** [ipTIME 다운로드](https://iptime.com/support/downloads)에서 받은 순정 펌웨어(`a3004nm_*.bin`)를 `sysupgrade -F -n`으로 올림. PR 작성자가 확인한 방법이고 이 저장소에서는 시험하지 않음.
- **부팅이 안 될 때:**
  - ipTIME 공식 복구 프로그램 **ipTIME Firmware Wizard(11ac)**(Windows)가 A3004NS-M을 지원함. 부트로더에 TFTP(192.168.0.1)로 펌웨어를 넣는 방식.
  - 시리얼 콘솔은 J4 단자, 57600 8N1. 핀 순서: [3V3] (TXD) (RXD) (GND). u-boot 메뉴에 TFTP로 커널을 받아 플래시에 쓰는 항목이 있음.

## 직접 빌드하기

```sh
./scripts/docker-build.sh v25.12.6   # Docker만 있으면 됨 → out/v25.12.6/
# 또는 OpenWrt 빌드 도구가 깔린 Debian/Ubuntu에서
./build.sh v25.12.6
```

- 넣고 싶은 패키지는 `config/a3004ns-m.seed`에 `CONFIG_PACKAGE_<이름>=y`로 추가.
- GitHub Actions가 매주 최신 25.12.x 정식판을 확인해서 아직 릴리스가 없으면 빌드해 올림.

## 알아둘 것

- 공식 패키지 저장소의 커널 모듈(kmod-*)은 커널 해시가 달라 설치되지 않을 수 있음. 필요한 건 위처럼 넣어서 빌드할 것.
- 2.4 GHz MAC 주소는 LAN MAC에 로컬 비트를 켠 값이라 순정과 다름.
- 5 GHz를 레이더 감지(DFS) 채널에 두면 부팅할 때 60초 동안 5 GHz가 안 뜸. 36~48이나 149~161 채널은 바로 뜸.
- PR이 OpenWrt 본가에 합쳐져 정식판에 들어가면 이 저장소는 필요 없음. 그때는 공식 이미지 사용.
- PR과 다른 점: 기기 정의에 `$(Device/dsa-migration)` 한 줄 추가(다른 ipTIME MT7621 기종과 동일). 이 줄이 없으면 이미지의 설정 호환 버전이 1.0으로 찍혀서, 업데이트할 때 설정 유지가 "config is incompatible (1.1->1.0)"으로 항상 막힘.

## 만든 사람들

- 기기 지원: Sungbo Eo ([mans0n](https://github.com/mans0n)), 원래 PR [openwrt/openwrt#4915](https://github.com/openwrt/openwrt/pull/4915)
- mt7615 DBDC 패치와 최신 OpenWrt로 다시 정리: Hyunwoo Kim ([hwkim3330](https://github.com/hwkim3330)), [openwrt/openwrt#24707](https://github.com/openwrt/openwrt/pull/24707)
- [OpenWrt](https://openwrt.org) 프로젝트

이 저장소는 위 작업을 OpenWrt 정식판에 얹어 빌드·배포만 함.

## 라이선스

GPL-2.0 (OpenWrt와 같음). [LICENSE](LICENSE)

---

## English

OpenWrt builds for the **ipTIME A3004NS-M** (MT7621A, 256 MiB RAM, 16 MiB SPI NOR, MT7615D DBDC 2.4 + 5 GHz, 5× GbE, USB 3.0). They are official OpenWrt release tags plus the not-yet-merged device support from [openwrt/openwrt#24707](https://github.com/openwrt/openwrt/pull/24707), which includes the mt7615 DBDC override this board needs for both bands.

**Not official OpenWrt. Flashing is at your own risk.**

**Tested (2026-12-01, OpenWrt 25.12.6):** initramfs flashed from stock firmware 16.00.8, sysupgrade to flash, both bands up at the same time (5 GHz client at VHT80 2×2, 866.7 Mbit/s), LAN1-4 and WAN links, settings survive reboot. Not tested here: USB, WPS button, reverting to stock.

**Install:**
1. Upload `a3004nm_openwrt-<ver>-initramfs_99_999.bin` in the stock web UI (manual firmware upgrade). The stock UI parses a version (`_NN_NNN`) from the file name, hence the suffix. Or use `scripts/flash-stock.sh`, which calls the same stock API (tested on 16.00.8).
2. OpenWrt comes up at 192.168.1.1 with its DHCP server on. Connect a PC directly.
3. Sysupgrade with the `squashfs-sysupgrade.bin` image **without keeping settings** (`sysupgrade -n`).

**Recover:** to go back to stock, `sysupgrade -F -n` the stock `a3004nm_*.bin` (untested here). If it no longer boots, use ipTIME's official recovery tool "ipTIME Firmware Wizard(11ac)" (lists A3004NS-M; bootloader TFTP to 192.168.0.1), or serial on J4 at 57600 8N1.

**Difference from the PR:** the device definition adds `$(Device/dsa-migration)` like the other ipTIME MT7621 boards. Without it the image carries compat version 1.0 while the board reports 1.1, so every sysupgrade that keeps settings is refused ("config is incompatible (1.1->1.0)").

**Build:** `./scripts/docker-build.sh v25.12.6` (Docker only) or `./build.sh v25.12.6`. A weekly GitHub Actions job builds the newest 25.12.x release if it is not released here yet.

**Credits:** device support by Sungbo Eo ([mans0n](https://github.com/mans0n), openwrt/openwrt#4915); DBDC fix and rebase by Hyunwoo Kim ([hwkim3330](https://github.com/hwkim3330), openwrt/openwrt#24707); the OpenWrt project. License: GPL-2.0.
