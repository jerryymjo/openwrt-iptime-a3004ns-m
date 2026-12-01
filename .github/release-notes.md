OpenWrt **@VER@** + [openwrt/openwrt#24707](https://github.com/openwrt/openwrt/pull/24707) (ipTIME A3004NS-M 지원 패치) 빌드.

> **주의:** 공식 OpenWrt 아님. 잘못되면 공유기가 안 켜질 수 있고 책임은 본인에게 있음. 복구 방법은 맨 아래.
> 순정 펌웨어 16.00.8에서 설치까지 확인함.

[English below](#english)

## 받을 파일

아래 **Assets**에서 두 개만 받으면 됨. **파일 이름은 바꾸지 말 것.**

| 파일 | 쓰는 곳 |
|---|---|
| ① `a3004nm_openwrt-@VER@-initramfs_99_999.bin` | 순정(ipTIME) 관리 화면에서 올리는 파일 |
| ② `openwrt-@VER@-iptime_a3004ns-m-squashfs-sysupgrade.bin` | OpenWrt 화면에서 올리는 파일 |

나머지는 안 받아도 됨(①과 같은 이미지의 원래 이름, 패키지 목록, 체크섬).

## 설치 (약 15분)

준비물: PC 1대, 랜선 1개.
**설치하는 동안 공유기 전원을 끄지 말 것.**

### 1단계. 선 정리

1. 위의 파일 두 개를 먼저 받아 둠. 이 단계부터 설치가 끝날 때까지 인터넷이 안 됨.
2. 공유기에 꽂힌 랜선을 전부 뽑음(인터넷 선, 다른 기기 선 모두). 전원선은 그대로.
3. PC를 공유기 **LAN 포트(1~4번 중 아무거나)** 에 랜선으로 연결. Wi-Fi 말고 유선으로.

> 왜 다 뽑나: 설치 중에 공유기가 192.168.1.1 주소로 바뀌면서 주소를 나눠 주기 시작함. 다른 공유기나 기기와 연결돼 있으면 그쪽 기기들이 엉뚱한 주소를 받아 인터넷이 끊길 수 있음.
>
> PC 네트워크 설정은 보통 그대로 두면 됨(자동으로 IP 받기).

### 2단계. 순정 화면에서 ① 올리기

1. 브라우저 주소창에 `192.168.0.1`(평소 쓰던 ipTIME 관리 주소) 입력 후 로그인.
2. **펌웨어 업그레이드** 메뉴 → **수동 업그레이드**.
3. **①** `a3004nm_openwrt-@VER@-initramfs_99_999.bin` 선택 → 업그레이드.
4. 3분 정도 기다림.

> "버전이 낮다"며 거부하면 파일 이름이 바뀐 것. 이름 끝이 `_99_999.bin`이어야 함.

### 3단계. OpenWrt 화면 열기

1. PC 랜선을 뺐다가 다시 꽂음(새 주소를 받기 위해).
2. 브라우저 주소창에 `192.168.1.1` 입력.
3. OpenWrt 로그인 화면이 나오면 성공. **Username** `root`, **Password**는 빈칸 그대로 **Log in**.

> 안 나오면 1~2분 더 기다렸다가 새로고침.
>
> 지금은 **임시 설치 상태**. 여기서 바꾼 설정은 재부팅하면 사라지므로 아무것도 바꾸지 말고 바로 4단계로.

### 4단계. ② 올려서 설치 마무리

1. 위쪽 메뉴 **System** → **Backup / Flash Firmware**.
2. 화면 아래 **Flash new firmware image** 칸의 **Flash image...** 클릭.
3. **②** `openwrt-@VER@-iptime_a3004ns-m-squashfs-sysupgrade.bin` 선택 → **Upload**.
4. 확인 창의 **Keep settings and retain the current configuration** 체크 해제(체크 표시 없애기).
5. **Continue** 클릭.
6. 4분 정도 기다림. 공유기가 알아서 재부팅됨.

여기까지 하면 설치 끝.

### 5단계. 처음 설정

1. PC 랜선을 뺐다 다시 꽂고 `192.168.1.1` 접속. `root` / 빈 비밀번호로 로그인.
2. **관리자 비밀번호 정하기:** **System** → **Administration** → **Router Password**에 새 비밀번호 두 번 입력 → **Save**.
3. **Wi-Fi 켜기:** **Network** → **Wireless**. 처음엔 꺼져 있음. `radio0`이 2.4 GHz, `radio1`이 5 GHz. 각각 아래처럼 설정.
   1. **Edit** 클릭.
   2. 위쪽 **Device Configuration** → **Advanced Settings** 탭 → **Country Code**를 `KR`로.
   3. 아래쪽 **Interface Configuration** → **General Setup** 탭 → **ESSID**에 Wi-Fi 이름 입력.
   4. 같은 곳 **Wireless Security** 탭 → **Encryption**은 `WPA2-PSK`, **Key**에 Wi-Fi 비밀번호(8자 이상) 입력.
   5. **Save** → 목록에서 **Enable**.

   둘 다 끝나면 화면 아래 **Save & Apply**.
4. **인터넷 연결:**
   - 공유기로 쓸 때: WAN 포트에 인터넷 선을 꽂으면 끝.
   - 다른 공유기 뒤에 Wi-Fi·허브로만 붙일 때: 아래 "AP로만 쓸 때" 참고.

### 6단계. 백업 (권장)

공유기마다 하나뿐인 부팅 프로그램과 무선 보정값을 PC에 받아 둠. 고장 났을 때 복구에 씀.

**System** → **Backup / Flash Firmware** → **Save mtdblock contents**에서 **Choose mtdblock** 목록의 `u-boot`, `config`, `factory`를 하나씩 골라 **Save mtdblock**. 받은 파일 세 개를 잘 보관.

## AP로만 쓸 때 (다른 공유기 뒤에 붙이기)

기존 공유기가 인터넷과 주소 나눠 주기를 맡고, 이 공유기는 Wi-Fi와 포트만 제공하는 방식. 예시는 기존 공유기가 `192.168.0.1`이고 이 공유기를 `192.168.0.2`로 쓰는 경우.

1. PC는 아직 이 공유기에만 연결된 상태로 둠.
2. 명령 창 열기: Windows는 시작 버튼 → `cmd` 입력 → **명령 프롬프트**. macOS는 **터미널**.
3. `ssh root@192.168.1.1` 입력 → 처음 나오는 질문에 `yes` → 5단계에서 정한 비밀번호 입력(입력해도 화면에 안 보이는 게 정상).
4. 아래 내용을 통째로 복사해 붙여 넣고 Enter. 맨 위 세 줄의 주소는 집 환경에 맞게 바꿀 것.

```sh
uci set network.lan.ipaddr='192.168.0.2'
uci set network.lan.gateway='192.168.0.1'
uci add_list network.lan.dns='192.168.0.1'
uci delete network.lan.ip6assign
uci delete network.wan
uci delete network.wan6
uci add_list network.@device[0].ports='wan'
uci set dhcp.lan.ignore='1'
uci set dhcp.lan.dhcpv6='disabled'
uci set dhcp.lan.ra='disabled'
uci commit
reboot
```

5. 1분쯤 뒤 이 공유기의 아무 포트(WAN 포함)와 기존 공유기의 LAN 포트를 랜선으로 연결. PC도 원래대로 연결.
6. 이후 관리 화면은 `192.168.0.2`.

> 이 명령이 하는 일: 주소를 192.168.0.2로 고정, 주소 나눠 주기(DHCP) 끄기, WAN 포트도 LAN 포트처럼 사용.
>
> `REMOTE HOST IDENTIFICATION HAS CHANGED` 오류가 나면 예전에 192.168.1.1을 쓰던 다른 기기 기록 때문. `ssh-keygen -R 192.168.1.1` 실행 후 다시 접속.

## 다음 버전으로 업데이트

새 릴리스의 ② 파일(`squashfs-sysupgrade.bin`)을 4단계처럼 올리면 됨. 이때는 **Keep settings**를 체크한 그대로 두면 설정이 유지됨. 따로 설치한 패키지는 다시 설치해야 함.

## 문제가 생겼을 때

- **순정으로 되돌리기:** [ipTIME 다운로드](https://iptime.com/support/downloads)에서 순정 펌웨어(`a3004nm_*.bin`)를 받아 SSH로 `/tmp`에 올린 뒤 `sysupgrade -F -n /tmp/<파일 이름>`. PR 작성자가 확인한 방법이고 여기서는 시험하지 않음.
- **부팅이 안 될 때:** ipTIME 공식 복구 프로그램 **ipTIME Firmware Wizard(11ac)** (Windows)가 A3004NS-M을 지원함. 자세한 내용은 [README](https://github.com/jerryymjo/openwrt-iptime-a3004ns-m#복구).

---

## English

OpenWrt **@VER@** + [openwrt/openwrt#24707](https://github.com/openwrt/openwrt/pull/24707) for the ipTIME A3004NS-M. Unofficial build, use at your own risk. Install tested from stock firmware 16.00.8.

**Files:** you only need ① `a3004nm_openwrt-@VER@-initramfs_99_999.bin` (upload from the stock web UI) and ② `openwrt-@VER@-iptime_a3004ns-m-squashfs-sysupgrade.bin` (upload from OpenWrt). Do not rename them.

**Install (about 15 min, do not power off while flashing):**
1. Download both files. Unplug every cable from the router except power, and connect one PC to a LAN port (1-4) by cable.
2. Stock web UI (`192.168.0.1`) → firmware upgrade → manual upgrade → upload ①. Wait about 3 minutes.
3. Unplug and replug the PC cable, open `192.168.1.1`, log in as `root` with an empty password. This is a temporary RAM system; do not configure anything yet.
4. **System → Backup / Flash Firmware → Flash image...** → upload ② → **untick "Keep settings and retain the current configuration"** → **Continue**. Wait about 4 minutes.
5. Log in again at `192.168.1.1`, set a password (**System → Administration**), and set up Wi-Fi (**Network → Wireless**: Country Code KR, ESSID, WPA2-PSK key, Enable, Save & Apply).
6. Recommended: download `u-boot`, `config` and `factory` under **Save mtdblock contents** on the same Backup / Flash Firmware page and keep them.

**Updating:** flash the next release's ② the same way; keeping settings works.

**Recovery:** `sysupgrade -F -n` the stock `a3004nm_*.bin` to go back (untested here), or use ipTIME's "ipTIME Firmware Wizard(11ac)" if it no longer boots. See the [README](https://github.com/jerryymjo/openwrt-iptime-a3004ns-m#english).
