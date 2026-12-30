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

THREADS=8          # 每个节点的并发连接数
WARMUP=3           # 预热秒数，不计入结果
MEASURE=7          # 计入结果的秒数
PROBE_JOBS=16      # 同时检测的节点数
QUICK_PER_ISP=5    # 三网测速中每个运营商使用的节点数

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

load_list() {
	local url
	echo " 正在获取最新节点列表..."
	for url in "${LIST_URLS[@]}"; do
		curl -fsSL --connect-timeout 5 -m 15 "$url" 2> /dev/null | head -c 2000000 | parse_list > "$WORKDIR/list"
		if [[ $(wc -l < "$WORKDIR/list") -ge 5 ]]; then
			LIST_INFO="在线列表"
			return
		fi
	done
	backup_list > "$WORKDIR/list"
	LIST_INFO="内置备份列表 (${BACKUP_DATE})"
	echo -e " ${YELLOW}在线列表获取失败，使用内置备份列表${PLAIN}"
}

# 检测单个节点，可用时输出：延迟|IP:端口|ID|运营商|位置|地址
probe() {
	local url="${1##*|}" out body code dns conn ip port
	out=$(curl -s --connect-timeout 5 -m 8 -w '\n%{http_code} %{time_namelookup} %{time_connect} %{remote_ip} %{remote_port}' "$url/hello" 2> /dev/null | tr -d '\0')
	body="${out%%$'\n'*}"
	read -r code dns conn ip port <<< "${out##*$'\n'}"
	[[ $code == 200 && $body == hello* ]] || return
	# 丢包会使单次连接时间明显偏高，因此共连接三次，取最低延迟
	{
		echo "200 $dns $conn"
		for _ in 1 2; do
			curl -s -o /dev/null --connect-timeout 5 -m 8 -w '%{http_code} %{time_namelookup} %{time_connect}\n' "$url/hello" 2> /dev/null
		done
	} | awk -v a="$ip:$port" -v n="$1" '
		$1 == 200 { ms = ($3 - $2) * 1000; if (!seen++ || ms < min) min = ms }
		END { printf "%.2f|%s|%s\n", min, a, n }'
}

# 检测所选运营商（* 为全部）的节点，跳过无响应的节点和指向同一服务器的重复地址
probe_all() {
	local isp="$1" id op loc url n=0
	rm -f "$WORKDIR"/probe.*
	while IFS='|' read -r id op loc url; do
		if [[ $isp == "三网" ]]; then
			[[ $op == "电信" || $op == "联通" || $op == "移动" ]] || continue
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
	local i
	{
		for (( i = 0; i < THREADS; i++ )); do
			curl -fs --connect-timeout 5 -m $((WARMUP + MEASURE + 3)) "$1/download?size=1000000000" 2> /dev/null &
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
	local pids=() start=()
	for (( i = 0; i < THREADS; i++ )); do
		curl -fs -X POST -T "$WORKDIR/zero" -H 'Expect:' -H 'Content-Type: application/octet-stream' \
			--connect-timeout 5 -m $((WARMUP + MEASURE + 3)) -o /dev/null "$1/upload" > /dev/null 2>&1 &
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
	up=$(test_upload "$url")
	printf "${RED}%-8s${YELLOW}%s${GREEN}%s" "$id" "$(pad "$isp" 8)" "$(pad "$loc" 22)"
	if [[ $down == "0.00" && $up == "0.00" ]]; then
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
	echo -e "  测速类型:    ${GREEN}0.${PLAIN} 取消测速    ${GREEN}1.${PLAIN} 三网测速    ${GREEN}2.${PLAIN} 详细测速"
	echo -ne "               ${GREEN}3.${PLAIN} 电信节点    ${GREEN}4.${PLAIN} 联通节点    ${GREEN}5.${PLAIN} 移动节点"
	while :; do echo
		read -rp "  请输入数字选择测速类型: " selection || exit 1
		if [[ ! $selection =~ ^[0-5]$ ]]; then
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
		1) scope="三网"; isps="电信 联通 移动"; limit=$QUICK_PER_ISP ;;
		2) scope="*" ;;
		3) scope="电信"; isps="电信" ;;
		4) scope="联通"; isps="联通" ;;
		5) scope="移动"; isps="移动" ;;
	esac

	echo "$LINE"
	start=$(date +%s)
	load_list
	echo " 正在检测节点是否可用..."
	probe_all "$scope"
	echo " 节点来源: ${LIST_INFO} | 检测地址: ${PROBED} 个 | 可用节点: ${ALIVE} 个"
	if [[ $selection == 2 ]]; then
		isps="电信 联通 移动 $(awk -F '|' '$4 != "电信" && $4 != "联通" && $4 != "移动" && !seen[$4]++ { print $4 }' "$WORKDIR/alive" | tr '\n' ' ')"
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
		echo -e "  ${GREEN}# 三网测速中每个运营商最多测试延迟最低的 ${QUICK_PER_ISP} 个节点，${PLAIN}"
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
	[[ -t 1 ]] && clear
	preinfo
	selecttest
	runtest
}

runall
