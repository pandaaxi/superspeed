#!/usr/bin/env bash

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
PURPLE="\033[0;35m"
CYAN='\033[0;36m'
PLAIN='\033[0m'

SCRIPT_DATE="2026/12/30"
BACKUP_DATE="2026/12/30"

# 节点列表来源，按顺序尝试，全部失败时使用脚本内置的备份列表
LIST_URLS=(
	"https://raw.githubusercontent.com/spiritLHLS/speedtest.cn-CN-ID/main/CN.csv"
	"https://cdn.jsdelivr.net/gh/spiritLHLS/speedtest.cn-CN-ID@main/CN.csv"
)

# TcpQuality 项目提供的三网节点（火山引擎 TOS 在各运营商的接入地址），只能测试下载
TOS_LIST_URL="https://tcpquality.ibsgss.uk/getNodes?format=tsv&scope=tos"

THREADS=8          # 每个节点的并发连接数
WARMUP=3           # 预热秒数，不计入结果
MEASURE=7          # 计入结果的秒数
PROBE_JOBS=16      # 同时检测的节点数
QUICK_PER_ISP=5    # 四网测速中每个运营商使用的节点数

LINE="——————————————————————————————————————————————————————————————"

# 每行格式：ID|运营商|位置|地址
backup_list() {
	cat <<'LIST'
427880|电信|江苏南京５Ｇ|http://5gnanjing.speedtest.jsinfo.net:8080
414947|电信|江苏镇江５Ｇ|http://5gzhenjiang.speedtest.jsinfo.net:8080
424509|电信|江苏苏州|http://4gsuzhou1.speedtest.jsinfo.net:8080
413712|电信|江苏镇江５Ｇ|https://5gzhenjiang.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080
412835|教育网|江苏苏州|https://speedtest.dukekunshan.edu.cn:8080
412074|电信|江苏苏州|https://4gsuzhou1.speedtest.jsinfo.net.prod.hosts.ooklaserver.net:8080
430074|联通|浙江杭州|https://node-124-160-78-98.speedtest.cn:51090
429934|华数|浙江杭州|http://speedtest.wasu.cn:8080
429982|华数|浙江杭州|https://speedtest.wasu.cn.prod.hosts.ooklaserver.net:8080
429798|电信|浙江杭州|http://cesu-hz.zjtelecom.com.cn:8080
429697|电信|浙江杭州|https://cesu-hz.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080
429799|电信|浙江宁波|http://cesu-nb.zjtelecom.com.cn:8080
429723|电信|浙江宁波|https://cesu-nb.zjtelecom.com.cn.prod.hosts.ooklaserver.net:8080
429244|电信|湖北武汉５Ｇ|https://node-59-175-206-86.speedtest.cn:51090
408038|电信|湖北武汉５Ｇ|https://vipspeedtest8.wuhan.net.cn:8080
430051|联通|福建福州５Ｇ|https://node-36-250-1-90.speedtest.cn:51090
408202|电信|河南新乡|https://node-219-150-218-123.speedtest.cn:51090
429766|联通|辽宁大连|https://node-124-93-198-18.speedtest.cn:51090
415123|联通|山西太原|https://node-218-26-162-114.speedtest.cn:51090
408042|电信|四川成都|http://speedtest1.sc.189.cn.prod.hosts.ooklaserver.net:8080
411622|电信|四川成都|http://speedtest1.sc.189.cn:8080
430054|联通|四川成都|https://cuscspeed.169ol.com.prod.hosts.ooklaserver.net:8080
430027|电信|甘肃兰州|https://node-125-76-88-10.speedtest.cn:51090
429238|电信|湖北武汉|https://node-58-49-35-34.speedtest.cn:51090
429787|广电|黑龙江绥化|https://node-111-42-93-106.speedtest.cn:51090
429788|广电|黑龙江绥化|https://node-111-42-93-105.speedtest.cn:51090
430077|联通|四川绵阳|http://mycuspeed.169ol.com:8080
429753|电信|湖南长沙５Ｇ|http://hntelecom5g.cn:8080
3|广电|重庆|https://speedtest1.cqccn.com.prod.hosts.ooklaserver.net:8080
1974|广电|重庆|http://speedtest1.cqccn.com:8080
1986|电信|上海|https://speedtest1.online.sh.cn:8080
433255|联通|四川南充|https://node-221-10-136-162.speedtest.cn:51090
433312|联通|上海５Ｇ|http://5g.shunicomtest.com:8088
425258|联通|天津|http://speedtest3.online.tj.cn:8080
429734|联通|上海５Ｇ|https://5g.shunicomtest.com.prod.hosts.ooklaserver.net:8088
414970|联通|北京|http://beijing.unicomtest.com.prod.hosts.ooklaserver.net:8080
415060|联通|北京|https://beijing.unicomtest.com:8080
429248|移动|浙江杭州|http://speedtest.139play.com:8080
429180|移动|浙江杭州|https://speedtest.139play.com.prod.hosts.ooklaserver.net:8080
433577|联通|四川成都|http://cuscspeed.169ol.com:8080
433579|移动|江苏南京|https://speedtest.jsqiuying.com:8080
2034|联通|福建福州|http://36.250.1.90:8080
412751|联通|辽宁沈阳|https://node-218-25-6-190.speedtest.cn:51090
429738|电信|江苏扬州|https://node-117-91-186-195.speedtest.cn:51090
433652|移动|福建福州|http://csfw.fj.chinamobile.com:8080
407806|联通|上海５Ｇ|https://5g.shunicomtest.com.prod.hosts.ooklaserver.net:8080
403958|联通|上海５Ｇ|http://5g.shunicomtest.com:8080
433654|移动|江苏南京|http://speedtest.jsqiuying.com.prod.hosts.ooklaserver.net:8080
433656|移动|福建福州|https://csfw.fj.chinamobile.com.prod.hosts.ooklaserver.net:8080
433663|移动|四川成都|https://node-112-45-112-83.speedtest.cn:51090
433666|联通|四川绵阳|http://mycuspeed.169ol.com.prod.hosts.ooklaserver.net:8080
414017|移动|四川成都|https://speedtest1.sc.chinamobile.com:8080
433671|联通|上海|http://mobile.shunicomtest.com:8080
433670|联通|上海|https://server-24447.prod.hosts.ooklaserver.net:8080
433672|联通|上海|https://mobile.shunicomtest.com.prod.hosts.ooklaserver.net:8080
415111|移动|江苏南京５Ｇ|https://node-183-213-92-194.speedtest.cn:51090
415112|移动|江苏南京５Ｇ|https://node-183-213-92-198.speedtest.cn:51090
LIST
}

# 在线列表之外的固定节点，每次都会一起检测
# 以 /backend 结尾的地址为高校公开的 LibreSpeed 测速站
extra_list() {
	cat <<'LIST'
NUAA|教育网|南京航空航天大学|http://speed.nuaa.edu.cn/backend
TONGJI|教育网|上海同济大学|https://dev.tongji.edu.cn/speedtest/backend
QLU|教育网|山东齐鲁工业大学|http://speed.qlu.edu.cn/backend
415157|广电|陕西咸阳|https://node-124-47-2-51.speedtest.cn:51090
LIST
}

# 无法获取 TcpQuality 节点时使用的备份，地址格式为 tos://地区/IP
tos_backup_list() {
	cat <<'LIST'
BJ-CT|电信|北京|tos://beijing/42.81.80.86
SH-CT|电信|上海|tos://shanghai/49.71.97.105
GD-CT|电信|广东|tos://guangzhou/14.119.66.1
BJ-CU|联通|北京|tos://beijing/221.194.175.109
BJ-CU|联通|北京|tos://beijing/119.250.10.0
SH-CU|联通|上海|tos://shanghai/122.97.126.106
SH-CU|联通|上海|tos://shanghai/122.97.126.101
GD-CU|联通|广东|tos://guangzhou/36.249.75.208
GD-CU|联通|广东|tos://guangzhou/157.255.228.102
BJ-CM|移动|北京|tos://beijing/120.255.0.180
SH-CM|移动|上海|tos://shanghai/36.156.86.79
SH-CM|移动|上海|tos://shanghai/223.109.53.225
GD-CM|移动|广东|tos://guangzhou/183.232.151.102
LIST
}

is_tos() {
	[[ $1 == tos://* ]]
}

# 设置节点的实际地址 BASE 和 curl 参数 CURL_ARGS，TOS 节点需要固定连接到指定运营商的 IP
set_target() {
	BASE="$1"
	CURL_ARGS=(-4 -s)
	if is_tos "$1"; then
		local region="${1#tos://}" ip="${1##*/}" host
		region="${region%%/*}"
		host="probe-bucket-${region}.tos-cn-${region}.volces.com"
		BASE="https://$host"
		CURL_ARGS+=(--resolve "$host:443:$ip")
	fi
}

is_libre() {
	[[ $1 == */backend ]]
}

checkcurl() {
	command -v curl > /dev/null 2>&1 && return
	if [[ $EUID -ne 0 ]]; then
		echo -e "${RED}缺少 curl，请先安装，或使用 root 用户运行本脚本！${PLAIN}"
		exit 1
	fi
	echo "正在安装 Curl"
	if command -v apt-get > /dev/null 2>&1; then
		apt-get update > /dev/null 2>&1
		apt-get -y install curl > /dev/null 2>&1
	elif command -v dnf > /dev/null 2>&1; then
		dnf -y install curl > /dev/null 2>&1
	elif command -v yum > /dev/null 2>&1; then
		yum -y install curl > /dev/null 2>&1
	fi
	if ! command -v curl > /dev/null 2>&1; then
		echo -e "${RED}curl 安装失败，请手动安装后重试！${PLAIN}"
		exit 1
	fi
}

# 把在线 CSV 转换为内部格式。列表来自第三方，不符合格式的行一律丢弃
parse_list() {
	LC_ALL=C awk -F ',' '
		function cjk(s) { return s ~ /^([\344-\351][\200-\277][\200-\277])+$/ }
		{ sub(/\r$/, "") }
		NR == 1 { sub(/^\357\273\277/, ""); for (i = 1; i <= NF; i++) col[$i] = i; next }
		!(("id" in col) && ("host" in col) && ("operator" in col) && ("province" in col) && ("city" in col) && ("pingUrl" in col)) { exit }
		{
			id = $col["id"]; host = $col["host"]; isp = $col["operator"]
			prov = $col["province"]; city = $col["city"]
			if (id !~ /^[0-9]+$/ || host !~ /^[A-Za-z0-9][A-Za-z0-9.-]*(:[0-9]+)?$/) next
			if (("active" in col) && $col["active"] == "0") next

			# 修正列表中标注错误的节点
			if (host ~ /shunicomtest\.com/) { isp = "联通"; prov = city = "上海" }
			if (host ~ /^5gzhenjiang\./) { prov = "江苏"; city = "镇江" }
			if (host ~ /^4gsuzhou/) { prov = "江苏"; city = "苏州" }

			if (!cjk(isp) || !cjk(prov) || !cjk(city)) next
			if (isp ~ /广电$/) isp = "广电"
			sub(/省$/, "", prov); sub(/市$/, "", prov); sub(/市$/, "", city)
			loc = (prov == city) ? city : prov city
			if (("sponsor" in col) && $col["sponsor"] ~ /5G/ || host ~ /^5g|5g\./) loc = loc "５Ｇ"
			scheme = ($col["pingUrl"] ~ /^https:/) ? "https" : "http"
			print id "|" isp "|" loc "|" scheme "://" host
		}'
}

# 转换 TcpQuality 的节点列表，不符合格式的行一律丢弃
parse_tos() {
	LC_ALL=C awk -F '\t' '
		{ sub(/\r$/, "") }
		$1 != "tos" || $2 != "4" || $6 !~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/ { next }
		{
			if ($4 == "电信") isp = "CT"; else if ($4 == "联通") isp = "CU"; else if ($4 == "移动") isp = "CM"; else next
			if ($8 == "tos-cn-beijing.volces.com") { id = "BJ"; loc = "北京"; region = "beijing" }
			else if ($8 == "tos-cn-shanghai.volces.com") { id = "SH"; loc = "上海"; region = "shanghai" }
			else if ($8 == "tos-cn-guangzhou.volces.com") { id = "GD"; loc = "广东"; region = "guangzhou" }
			else next
			print id "-" isp "|" $4 "|" loc "|tos://" region "/" $6
		}'
}

# 追加在线列表之外的节点
add_extra() {
	extra_list >> "$WORKDIR/list"
	curl -fsSL --connect-timeout 5 -m 10 "$TOS_LIST_URL" 2> /dev/null | head -c 200000 | parse_tos | head -n 100 > "$WORKDIR/tos"
	[[ -s "$WORKDIR/tos" ]] || tos_backup_list > "$WORKDIR/tos"
	cat "$WORKDIR/tos" >> "$WORKDIR/list"
}

load_list() {
	local url
	echo " 正在获取最新节点列表..."
	for url in "${LIST_URLS[@]}"; do
		curl -fsSL --connect-timeout 5 -m 15 "$url" 2> /dev/null | head -c 2000000 | parse_list > "$WORKDIR/list"
		if [[ $(wc -l < "$WORKDIR/list") -ge 5 ]]; then
			LIST_INFO="在线列表"
			add_extra
			return
		fi
	done
	backup_list > "$WORKDIR/list"
	add_extra
	LIST_INFO="内置备份列表 (${BACKUP_DATE})"
	echo -e " ${YELLOW}在线列表获取失败，使用内置备份列表${PLAIN}"
}

# 部分节点的 IPv6 地址无响应，因此检测和测速统一使用 IPv4
# 检测单个节点，可用时输出：延迟|IP:端口|ID|运营商|位置|地址
probe() {
	local url="${1##*|}" out body code dns conn ip port check="hello" expect="hello*"
	local ok=200 BASE CURL_ARGS
	is_libre "$url" && check="empty.php" expect=""
	set_target "$url"
	if is_tos "$url"; then
		check="download/test" expect="*" ok=206
		CURL_ARGS+=(-r 0-0)
	fi
	out=$(curl "${CURL_ARGS[@]}" --connect-timeout 5 -m 8 -w '\n%{http_code} %{time_namelookup} %{time_connect} %{remote_ip} %{remote_port}' "$BASE/$check" 2> /dev/null | tr -d '\0')
	body="${out%%$'\n'*}"
	read -r code dns conn ip port <<< "${out##*$'\n'}"
	# LibreSpeed 的检测页面内容为空，$expect 不加引号以便使用通配符
	[[ $code == "$ok" && $body == $expect ]] || return
	# 同一地区同一运营商的 TOS 节点只保留延迟最低的一个
	is_tos "$url" && ip="tos" port="${1%%|*}"
	# 丢包会使单次连接时间明显偏高，因此共连接三次，取最低延迟
	{
		echo "$ok $dns $conn"
		for _ in 1 2; do
			curl "${CURL_ARGS[@]}" -o /dev/null --connect-timeout 5 -m 8 -w '%{http_code} %{time_namelookup} %{time_connect}\n' "$BASE/$check" 2> /dev/null
		done
	} | awk -v ok="$ok" -v a="$ip:$port" -v n="$1" '
		$1 == ok { ms = ($3 - $2) * 1000; if (!seen++ || ms < min) min = ms }
		END { printf "%.2f|%s|%s\n", min, a, n }'
}

# 检测所选运营商（* 为全部）的节点，跳过无响应的节点和指向同一服务器的重复地址
probe_all() {
	local isp="$1" id op loc url n=0
	rm -f "$WORKDIR"/probe.*
	while IFS='|' read -r id op loc url; do
		if [[ $isp == "四网" ]]; then
			[[ $op == "电信" || $op == "联通" || $op == "移动" || $op == "教育网" ]] || continue
		elif [[ $isp != "*" && $op != "$isp" ]]; then
			continue
		fi
		n=$((n + 1))
		probe "$id|$op|$loc|$url" > "$WORKDIR/probe.$n" < /dev/null &
		(( n % PROBE_JOBS == 0 )) && wait
	done < "$WORKDIR/list"
	wait
	PROBED=$n
	cat "$WORKDIR"/probe.* 2> /dev/null | sort -t '|' -k1,1n | awk -F '|' '!seen[$2]++' > "$WORKDIR/alive"
	ALIVE=$(wc -l < "$WORKDIR/alive")
}

now_ms() {
	echo $(( $(date +%s%N) / 1000000 ))
}

to_mbps() {
	awk -v b="$1" -v ms="$2" 'BEGIN { if (ms > 0) printf "%.2f", b * 8 / ms / 1000; else print "0.00" }'
}

# 多个连接同时下载，丢弃预热阶段的数据后统计字节数
test_download() {
	local i file="download?size=1000000000"
	local BASE CURL_ARGS
	set_target "$1"
	is_libre "$1" && file="garbage.php?ckSize=1000"
	is_tos "$1" && file="download/test"
	{
		for (( i = 0; i < THREADS; i++ )); do
			curl "${CURL_ARGS[@]}" -f --connect-timeout 5 -m $((WARMUP + MEASURE + 3)) "$BASE/$file" 2> /dev/null &
		done
		wait
	} | {
		timeout "$WARMUP" cat > /dev/null
		local begin bytes
		begin=$(now_ms)
		bytes=$(timeout "$MEASURE" cat | wc -c)
		to_mbps "$bytes" $(( $(now_ms) - begin ))
	}
}

# 多个连接同时上传，通过 curl 进程已读取的字节数统计预热之后的上传量
test_upload() {
	local i pid begin end before after total=0
	local pids=() start=() args=(-T "$WORKDIR/zero" "$1/upload")
	# LibreSpeed 限制单次上传大小，改为在同一连接中连续上传 20MB 的文件
	if is_libre "$1"; then
		args=()
		for (( i = 0; i < 50; i++ )); do
			args+=(-T "$WORKDIR/zero20" "$1/empty.php")
		done
	fi
	for (( i = 0; i < THREADS; i++ )); do
		curl -4 -fs -X POST -H 'Expect:' -H 'Content-Type: application/octet-stream' \
			--connect-timeout 5 -m $((WARMUP + MEASURE + 3)) "${args[@]}" > /dev/null 2>&1 &
		pids+=($!)
	done
	sleep "$WARMUP"
	begin=$(now_ms)
	for i in "${!pids[@]}"; do
		start[i]=$(awk '/^rchar/ { print $2 }' "/proc/${pids[i]}/io" 2> /dev/null)
	done
	sleep "$MEASURE"
	end=$(now_ms)
	for i in "${!pids[@]}"; do
		before=${start[i]}
		after=$(awk '/^rchar/ { print $2 }' "/proc/${pids[i]}/io" 2> /dev/null)
		[[ -n $before && -n $after ]] && total=$((total + after - before))
	done
	kill "${pids[@]}" 2> /dev/null
	wait "${pids[@]}" 2> /dev/null
	to_mbps "$total" $((end - begin))
}

# 用空格补齐到指定的显示宽度，汉字和全角字符占两格
pad() {
	local LC_ALL=C text="$1" bytes
	bytes=${#text}
	printf '%s%*s' "$text" $(( $2 > bytes / 3 * 2 ? $2 - bytes / 3 * 2 : 0 )) ''
}

speed_test() {
	local latency="$1" id="$3" isp="$4" loc="$5" url="$6" down up
	down=$(test_download "$url")
	# TOS 是第三方存储空间，不向其写入数据，因此不测试上传
	if is_tos "$url"; then up="-"; else up=$(test_upload "$url"); fi
	printf "${RED}%-8s${YELLOW}%s${GREEN}%s" "$id" "$(pad "$isp" 8)" "$(pad "$loc" 22)"
	if [[ $down == "0.00" && ( $up == "0.00" || $up == "-" ) ]]; then
		printf "${RED}测试失败${PLAIN}\n"
	else
		printf "${CYAN}↑ %-10s${BLUE}↓ %-10s${PURPLE}%-8s${PLAIN}\n" "$up" "$down" "$latency"
		TESTED=$((TESTED + 1))
	fi
}

# 测试某个运营商的节点，第二个参数为数量上限（0 为不限）
test_isp() {
	local isp="$1" limit="$2" latency addr id op loc url n=0
	while IFS='|' read -r latency addr id op loc url <&3; do
		[[ $op == "$isp" ]] || continue
		n=$((n + 1))
		(( limit > 0 && n > limit )) && break
		speed_test "$latency" "$addr" "$id" "$op" "$loc" "$url"
	done 3< "$WORKDIR/alive"
	[[ $n -eq 0 ]] && echo -e "${YELLOW}${isp}: 当前没有可以连接的节点${PLAIN}"
}

preinfo() {
	echo "$LINE"
	echo " SuperSpeed 全面测速修复版. By UXH & ernisn & oooldking"
	echo " 节点更新: 每次运行时自动获取 | 脚本更新: ${SCRIPT_DATE}"
	echo " Github: https://github.com/pandaaxi/superspeed"
	echo "$LINE"
}

selecttest() {
	echo -e "  测速类型:    ${GREEN}0.${PLAIN} 取消测速    ${GREEN}1.${PLAIN} 四网测速    ${GREEN}2.${PLAIN} 详细测速"
	echo -ne "               ${GREEN}3.${PLAIN} 电信节点    ${GREEN}4.${PLAIN} 联通节点    ${GREEN}5.${PLAIN} 移动节点"
	echo -ne "\n               ${GREEN}6.${PLAIN} 教育网节点"
	while :; do echo
		read -rp "  请输入数字选择测速类型: " selection || exit 1
		if [[ ! $selection =~ ^[0-6]$ ]]; then
			echo -ne "  ${RED}输入错误${PLAIN}, 请输入正确的数字!"
		else
			break
		fi
	done
}

runtest() {
	local start time isp limit=0 scope isps
	case "$selection" in
		0) exit 0 ;;
		1) scope="四网"; isps="电信 联通 移动 教育网"; limit=$QUICK_PER_ISP ;;
		2) scope="*" ;;
		3) scope="电信"; isps="电信" ;;
		4) scope="联通"; isps="联通" ;;
		5) scope="移动"; isps="移动" ;;
		6) scope="教育网"; isps="教育网" ;;
	esac

	echo "$LINE"
	start=$(date +%s)
	load_list
	echo " 正在检测节点是否可用..."
	probe_all "$scope"
	echo " 节点来源: ${LIST_INFO} | 检测地址: ${PROBED} 个 | 可用节点: ${ALIVE} 个"
	if [[ $selection == 2 ]]; then
		isps="电信 联通 移动 教育网 $(awk -F '|' '$4 != "电信" && $4 != "联通" && $4 != "移动" && $4 != "教育网" && !seen[$4]++ { print $4 }' "$WORKDIR/alive" | tr '\n' ' ')"
	fi

	echo "$LINE"
	echo "ID      运营商  位置                  上传/Mbps   下载/Mbps   延迟/ms"
	TESTED=0
	for isp in $isps; do
		test_isp "$isp" "$limit"
	done

	echo "$LINE"
	time=$(( $(date +%s) - start ))
	if [[ $time -gt 60 ]]; then
		echo "  测试完成, 本次测速耗时: $((time / 60)) 分 $((time % 60)) 秒"
	else
		echo "  测试完成, 本次测速耗时: ${time} 秒"
	fi
	echo "  当前时间: $(TZ=UTC-8 date '+%Y-%m-%d %H:%M:%S')"
	if [[ $selection == 1 ]]; then
		echo -e "  ${GREEN}# 四网测速中每个运营商最多测试延迟最低的 ${QUICK_PER_ISP} 个节点，${PLAIN}"
		echo -e "  ${GREEN}# 如果需要测试全部可用节点，请选择详细测速或单独的运营商${PLAIN}"
	fi
	[[ $TESTED -gt 0 ]]
}

cleanup() {
	local pids
	pids=$(jobs -p)
	[[ -n $pids ]] && kill $pids 2> /dev/null
	[[ -n $WORKDIR ]] && rm -rf "$WORKDIR"
}

runall() {
	checkcurl
	WORKDIR=$(mktemp -d "${TMPDIR:-/tmp}/superspeed.XXXXXX") || exit 1
	trap cleanup EXIT
	trap 'echo; exit 130' INT TERM
	truncate -s 1G "$WORKDIR/zero"    # 稀疏文件，不占用磁盘空间
	truncate -s 20M "$WORKDIR/zero20"
	[[ -t 1 ]] && clear
	preinfo
	selecttest
	runtest
}

runall
