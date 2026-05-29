#!/bin/bash

# =============================================================================
#  ██████╗ ███████╗ ██████╗ ██████╗ ███╗   ██╗██████╗  ██████╗ ██████╗  ██████╗
#  ██╔══██╗██╔════╝██╔════╝██╔═══██╗████╗  ██║╚════██╗██╔═══██╗╚════██╗██╔════╝
#  ██████╔╝█████╗  ██║     ██║   ██║██╔██╗ ██║ █████╔╝██║   ██║ █████╔╝███████╗
#  ██╔══██╗██╔══╝  ██║     ██║   ██║██║╚██╗██║██╔═══╝ ██║   ██║██╔═══╝ ╚════██║
#  ██║  ██║███████╗╚██████╗╚██████╔╝██║ ╚████║███████╗╚██████╔╝███████╗██████╔╝
#  ╚═╝  ╚═╝╚══════╝ ╚═════╝ ╚═════╝ ╚═╝  ╚═══╝╚══════╝ ╚═════╝ ╚══════╝╚═════╝
# =============================================================================
#                    [ ULTIMATE RECON FRAMEWORK 2026 ]
#              Author: Nipun Dillshan Senevirathne
#              Purpose: Elite Subdomain Enumeration & Probing
# =============================================================================

# ─────────────────────────────────────────────────────────────────────────────
# COLORS & STYLES
# ─────────────────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'
BLINK='\033[5m'

# ─────────────────────────────────────────────────────────────────────────────
# BANNER
# ─────────────────────────────────────────────────────────────────────────────
print_banner() {
    clear
    echo -e "${RED}"
    echo -e "  ██████╗ ███████╗ ██████╗ ██████╗ ███╗   ██╗██████╗  ██████╗ ██████╗  ██████╗ "
    echo -e "  ██╔══██╗██╔════╝██╔════╝██╔═══██╗████╗  ██║╚════██╗██╔═══██╗╚════██╗██╔════╝ "
    echo -e "  ██████╔╝█████╗  ██║     ██║   ██║██╔██╗ ██║ █████╔╝██║   ██║ █████╔╝███████╗ "
    echo -e "  ██╔══██╗██╔══╝  ██║     ██║   ██║██║╚██╗██║██╔═══╝ ██║   ██║██╔═══╝ ╚════██║ "
    echo -e "  ██║  ██║███████╗╚██████╗╚██████╔╝██║ ╚████║███████╗╚██████╔╝███████╗██████╔╝ "
    echo -e "  ╚═╝  ╚═╝╚══════╝ ╚═════╝ ╚═════╝ ╚═╝  ╚═══╝╚══════╝ ╚═════╝ ╚══════╝╚═════╝ "
    echo -e "${RESET}"
    echo -e "${CYAN}  ════════════════════════════════════════════════════════════════════════════${RESET}"
    echo -e "${WHITE}${BOLD}                      [ ULTIMATE RECON FRAMEWORK 2026 ]${RESET}"
    echo -e "${YELLOW}                   ⚡  Blazing Fast • Intelligent • Precise  ⚡${RESET}"
    echo -e "${CYAN}  ════════════════════════════════════════════════════════════════════════════${RESET}"
    echo -e "${DIM}${MAGENTA}                    Author  :  Nipun Dillshan Senevirathne${RESET}"
    echo -e "${DIM}${MAGENTA}                    Version :  2026.1.0${RESET}"
    echo -e "${DIM}${MAGENTA}                    Purpose :  Elite Subdomain Enumeration & Probing${RESET}"
    echo -e "${CYAN}  ════════════════════════════════════════════════════════════════════════════${RESET}"
    echo ""
}

# ─────────────────────────────────────────────────────────────────────────────
# LOGGING HELPERS
# ─────────────────────────────────────────────────────────────────────────────
info()    { echo -e "${CYAN}  [${WHITE}*${CYAN}]${RESET} $1"; }
success() { echo -e "${GREEN}  [${WHITE}✔${GREEN}]${RESET} $1"; }
warn()    { echo -e "${YELLOW}  [${WHITE}!${YELLOW}]${RESET} $1"; }
error()   { echo -e "${RED}  [${WHITE}✘${RED}]${RESET} $1"; }
step()    { echo -e "\n${MAGENTA}  ┌─────────────────────────────────────────────────${RESET}"; \
            echo -e "${MAGENTA}  │${BOLD}${WHITE}  $1${RESET}"; \
            echo -e "${MAGENTA}  └─────────────────────────────────────────────────${RESET}"; }
divider() { echo -e "${DIM}${CYAN}  ─────────────────────────────────────────────────────────────────────────${RESET}"; }

# ─────────────────────────────────────────────────────────────────────────────
# SPINNER
# ─────────────────────────────────────────────────────────────────────────────
spinner_pid=""

start_spinner() {
    local msg="$1"
    local spinstr='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
    (
        i=0
        while true; do
            ch="${spinstr:$((i % ${#spinstr})):1}"
            printf "\r${CYAN}  [${YELLOW}%s${CYAN}]${RESET} %s  " "$ch" "$msg"
            sleep 0.08
            ((i++))
        done
    ) &
    spinner_pid=$!
    disown $spinner_pid 2>/dev/null
}

stop_spinner() {
    if [[ -n "$spinner_pid" ]]; then
        kill "$spinner_pid" 2>/dev/null
        wait "$spinner_pid" 2>/dev/null
        spinner_pid=""
        printf "\r\033[K"
    fi
}

# ─────────────────────────────────────────────────────────────────────────────
# DEPENDENCY CHECK
# ─────────────────────────────────────────────────────────────────────────────
check_tools() {
    step "🔍 Checking Required Tools"
    echo ""

    local tools=("subfinder" "assetfinder" "httpx" "curl" "anew" "dnsx")
    local optional_tools=("findomain" "chaos" "github-subdomains" "crt")
    local missing=()
    local missing_optional=()

    for tool in "${tools[@]}"; do
        if command -v "$tool" &>/dev/null; then
            success "${GREEN}${tool}${RESET} is installed"
        else
            # Try alternate names
            if [[ "$tool" == "httpx" ]] && command -v "httpx-toolkit" &>/dev/null; then
                success "${GREEN}httpx-toolkit${RESET} is installed (using as httpx)"
                alias httpx='httpx-toolkit' 2>/dev/null
            else
                error "${RED}${tool}${RESET} is NOT installed"
                missing+=("$tool")
            fi
        fi
    done

    echo ""
    info "Checking optional tools..."
    for tool in "${optional_tools[@]}"; do
        if command -v "$tool" &>/dev/null; then
            success "${GREEN}${tool}${RESET} is available ${DIM}(optional)${RESET}"
        else
            warn "${YELLOW}${tool}${RESET} not found ${DIM}(optional — skipping)${RESET}"
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        echo ""
        error "Missing required tools: ${missing[*]}"
        echo ""
        echo -e "${YELLOW}  Install missing tools:${RESET}"
        for t in "${missing[@]}"; do
            case "$t" in
                subfinder)   echo -e "  ${DIM}→ go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest${RESET}" ;;
                assetfinder) echo -e "  ${DIM}→ go install github.com/tomnomnom/assetfinder@latest${RESET}" ;;
                httpx)       echo -e "  ${DIM}→ go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest${RESET}" ;;
                anew)        echo -e "  ${DIM}→ go install github.com/tomnomnom/anew@latest${RESET}" ;;
                dnsx)        echo -e "  ${DIM}→ go install -v github.com/projectdiscovery/dnsx/cmd/dnsx@latest${RESET}" ;;
            esac
        done
        echo ""
        read -rp "  Continue without missing tools? (some modules will be skipped) [y/N]: " cont
        [[ "$cont" != "y" && "$cont" != "Y" ]] && { echo -e "\n  ${RED}Aborted.${RESET}\n"; exit 1; }
    fi
}

# ─────────────────────────────────────────────────────────────────────────────
# SETUP OUTPUT DIRECTORY
# ─────────────────────────────────────────────────────────────────────────────
setup_output_dir() {
    local domain="$1"
    OUTPUT_DIR="recon_${domain}_$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$OUTPUT_DIR"
    TEMP_DIR="$OUTPUT_DIR/.tmp"
    mkdir -p "$TEMP_DIR"
    LOG_FILE="$OUTPUT_DIR/recon2026.log"

    info "Output directory: ${WHITE}${OUTPUT_DIR}/${RESET}"
    divider
}

# ─────────────────────────────────────────────────────────────────────────────
# PASSIVE SUBDOMAIN ENUMERATION (PARALLEL)
# ─────────────────────────────────────────────────────────────────────────────
run_subfinder() {
    local domain="$1"
    if command -v subfinder &>/dev/null; then
        subfinder -d "$domain" -silent -all -recursive \
            -t 100 -timeout 30 \
            -o "$TEMP_DIR/subfinder.txt" 2>>"$LOG_FILE"
        local count
        count=$(wc -l < "$TEMP_DIR/subfinder.txt" 2>/dev/null || echo 0)
        echo "$count"
    else
        echo "0"
    fi
}

run_assetfinder() {
    local domain="$1"
    if command -v assetfinder &>/dev/null; then
        assetfinder --subs-only "$domain" \
            > "$TEMP_DIR/assetfinder.txt" 2>>"$LOG_FILE"
        local count
        count=$(wc -l < "$TEMP_DIR/assetfinder.txt" 2>/dev/null || echo 0)
        echo "$count"
    else
        echo "0"
    fi
}

run_findomain() {
    local domain="$1"
    if command -v findomain &>/dev/null; then
        findomain -t "$domain" -q \
            > "$TEMP_DIR/findomain.txt" 2>>"$LOG_FILE"
        local count
        count=$(wc -l < "$TEMP_DIR/findomain.txt" 2>/dev/null || echo 0)
        echo "$count"
    else
        echo "0"
    fi
}

run_crtsh() {
    local domain="$1"
    # Query crt.sh for certificate transparency logs
    curl -s "https://crt.sh/?q=%25.${domain}&output=json" 2>>"$LOG_FILE" | \
        python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    seen = set()
    for entry in data:
        names = entry.get('name_value', '').split('\n')
        for name in names:
            name = name.strip().lstrip('*.')
            if name and '${domain}' in name and name not in seen:
                seen.add(name)
                print(name)
except:
    pass
" > "$TEMP_DIR/crtsh.txt" 2>>"$LOG_FILE"
    local count
    count=$(wc -l < "$TEMP_DIR/crtsh.txt" 2>/dev/null || echo 0)
    echo "$count"
}

run_riddler() {
    local domain="$1"
    curl -s "https://riddler.io/search/exportcsv?q=pld:${domain}" 2>>"$LOG_FILE" | \
        grep -Po "(([\w.-]*)\.([\w]*)\.${domain})" | \
        sort -u > "$TEMP_DIR/riddler.txt" 2>>"$LOG_FILE"
    local count
    count=$(wc -l < "$TEMP_DIR/riddler.txt" 2>/dev/null || echo 0)
    echo "$count"
}

run_hackertarget() {
    local domain="$1"
    curl -s "https://api.hackertarget.com/hostsearch/?q=${domain}" 2>>"$LOG_FILE" | \
        grep -oP "[a-zA-Z0-9._-]+\.${domain}" | \
        sort -u > "$TEMP_DIR/hackertarget.txt" 2>>"$LOG_FILE"
    local count
    count=$(wc -l < "$TEMP_DIR/hackertarget.txt" 2>/dev/null || echo 0)
    echo "$count"
}

run_alienvault() {
    local domain="$1"
    curl -s "https://otx.alienvault.com/api/v1/indicators/domain/${domain}/passive_dns" 2>>"$LOG_FILE" | \
        python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    seen = set()
    for entry in data.get('passive_dns', []):
        hn = entry.get('hostname', '').strip()
        if hn and '${domain}' in hn and hn not in seen:
            seen.add(hn)
            print(hn)
except:
    pass
" > "$TEMP_DIR/alienvault.txt" 2>>"$LOG_FILE"
    local count
    count=$(wc -l < "$TEMP_DIR/alienvault.txt" 2>/dev/null || echo 0)
    echo "$count"
}

run_rapiddns() {
    local domain="$1"
    curl -s "https://rapiddns.io/subdomain/${domain}?full=1" 2>>"$LOG_FILE" | \
        grep -oP "[a-zA-Z0-9._-]+\.${domain}" | \
        sort -u > "$TEMP_DIR/rapiddns.txt" 2>>"$LOG_FILE"
    local count
    count=$(wc -l < "$TEMP_DIR/rapiddns.txt" 2>/dev/null || echo 0)
    echo "$count"
}

run_github_subdomains() {
    local domain="$1"
    if command -v github-subdomains &>/dev/null && [[ -n "$GITHUB_TOKEN" ]]; then
        github-subdomains -d "$domain" -t "$GITHUB_TOKEN" -o "$TEMP_DIR/github.txt" 2>>"$LOG_FILE"
        local count
        count=$(wc -l < "$TEMP_DIR/github.txt" 2>/dev/null || echo 0)
        echo "$count"
    else
        echo "0"
    fi
}

run_chaos() {
    local domain="$1"
    if command -v chaos &>/dev/null && [[ -n "$CHAOS_KEY" ]]; then
        chaos -d "$domain" -silent -o "$TEMP_DIR/chaos.txt" 2>>"$LOG_FILE"
        local count
        count=$(wc -l < "$TEMP_DIR/chaos.txt" 2>/dev/null || echo 0)
        echo "$count"
    else
        echo "0"
    fi
}

# ─────────────────────────────────────────────────────────────────────────────
# PARALLEL ENUMERATION RUNNER
# ─────────────────────────────────────────────────────────────────────────────
enumerate_subdomains() {
    local domain="$1"

    step "🚀 Passive Subdomain Enumeration"
    echo ""

    declare -A job_pids
    declare -A job_names

    # Launch all tools in parallel
    echo -e "  ${CYAN}Launching all enumeration engines in parallel...${RESET}\n"

    run_subfinder "$domain"     & job_pids["subfinder"]=$!;     job_names["subfinder"]="Subfinder (recursive)"
    run_assetfinder "$domain"   & job_pids["assetfinder"]=$!;   job_names["assetfinder"]="AssetFinder"
    run_findomain "$domain"     & job_pids["findomain"]=$!;     job_names["findomain"]="Findomain"
    run_crtsh "$domain"         & job_pids["crtsh"]=$!;         job_names["crtsh"]="crt.sh (cert transparency)"
    run_riddler "$domain"       & job_pids["riddler"]=$!;       job_names["riddler"]="Riddler.io"
    run_hackertarget "$domain"  & job_pids["hackertarget"]=$!;  job_names["hackertarget"]="HackerTarget"
    run_alienvault "$domain"    & job_pids["alienvault"]=$!;    job_names["alienvault"]="AlienVault OTX"
    run_rapiddns "$domain"      & job_pids["rapiddns"]=$!;      job_names["rapiddns"]="RapidDNS"
    run_github_subdomains "$domain" & job_pids["github"]=$!;   job_names["github"]="GitHub Subdomains"
    run_chaos "$domain"         & job_pids["chaos"]=$!;         job_names["chaos"]="ProjectDiscovery Chaos"

    # Wait for each and report
    for key in "${!job_pids[@]}"; do
        local pid="${job_pids[$key]}"
        local name="${job_names[$key]}"
        wait "$pid" 2>/dev/null
        local tmpfile="$TEMP_DIR/${key}.txt"
        if [[ -f "$tmpfile" ]]; then
            local count
            count=$(grep -c . "$tmpfile" 2>/dev/null || echo 0)
            if [[ "$count" -gt 0 ]]; then
                success "${GREEN}${name}${RESET} → ${WHITE}${count}${RESET} subdomains"
            else
                warn "${YELLOW}${name}${RESET} → ${DIM}0 results${RESET}"
            fi
        else
            warn "${YELLOW}${name}${RESET} → ${DIM}skipped / not installed${RESET}"
        fi
    done
}

# ─────────────────────────────────────────────────────────────────────────────
# DEDUPLICATION & CLEANING
# ─────────────────────────────────────────────────────────────────────────────
deduplicate_and_save() {
    local domain="$1"

    step "🧹 Deduplication & Cleaning"
    echo ""

    start_spinner "Merging and deduplicating all results..."

    # Merge all temp files, filter valid subdomains, deduplicate
    cat "$TEMP_DIR"/*.txt 2>/dev/null | \
        grep -oP "[a-zA-Z0-9._-]+\.${domain}" | \
        tr '[:upper:]' '[:lower:]' | \
        sort -u | \
        grep -v "^\." | \
        grep -v "\.\." | \
        grep -E "^[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?)*$" \
        > "$OUTPUT_DIR/subdomains.txt"

    stop_spinner

    local total
    total=$(wc -l < "$OUTPUT_DIR/subdomains.txt" 2>/dev/null || echo 0)

    success "Deduplicated! Total unique subdomains: ${GREEN}${BOLD}${total}${RESET}"
    info "Saved to: ${WHITE}${OUTPUT_DIR}/subdomains.txt${RESET}"
    divider
}

# ─────────────────────────────────────────────────────────────────────────────
# DNS RESOLUTION VALIDATION (optional pre-filter with dnsx)
# ─────────────────────────────────────────────────────────────────────────────
dns_resolve() {
    local domain="$1"

    if command -v dnsx &>/dev/null; then
        step "🌐 DNS Resolution Validation"
        echo ""
        start_spinner "Resolving DNS for all subdomains..."

        dnsx -l "$OUTPUT_DIR/subdomains.txt" \
            -silent -r 8.8.8.8,1.1.1.1,8.8.4.4 \
            -t 100 -timeout 5 \
            -o "$OUTPUT_DIR/subdomains_resolved.txt" 2>>"$LOG_FILE"

        stop_spinner

        local resolved
        resolved=$(wc -l < "$OUTPUT_DIR/subdomains_resolved.txt" 2>/dev/null || echo 0)
        success "DNS-resolved subdomains: ${GREEN}${BOLD}${resolved}${RESET}"
        info "Saved to: ${WHITE}${OUTPUT_DIR}/subdomains_resolved.txt${RESET}"

        # Use resolved list for probing if available
        if [[ "$resolved" -gt 0 ]]; then
            cp "$OUTPUT_DIR/subdomains_resolved.txt" "$OUTPUT_DIR/subdomains_probe.txt"
        else
            cp "$OUTPUT_DIR/subdomains.txt" "$OUTPUT_DIR/subdomains_probe.txt"
        fi
        divider
    else
        cp "$OUTPUT_DIR/subdomains.txt" "$OUTPUT_DIR/subdomains_probe.txt"
    fi
}

# ─────────────────────────────────────────────────────────────────────────────
# HTTP PROBING
# ─────────────────────────────────────────────────────────────────────────────
probe_live_hosts() {

    step "🔥 HTTP/S Probing — Live Host Detection"
    echo ""

    # Determine httpx binary
    local httpx_bin=""
    if command -v httpx-toolkit &>/dev/null; then
        httpx_bin="httpx-toolkit"
    elif command -v httpx &>/dev/null; then
        httpx_bin="httpx"
    else
        error "httpx / httpx-toolkit not found! Skipping probe."
        return 1
    fi

    local probe_file="$OUTPUT_DIR/subdomains_probe.txt"
    local total_probe
    total_probe=$(wc -l < "$probe_file" 2>/dev/null || echo 0)

    info "Probing ${WHITE}${total_probe}${RESET} subdomains on ports ${CYAN}80, 443, 8080, 8000, 8888${RESET}"
    info "Threads: ${WHITE}200${RESET}  |  Engine: ${WHITE}${httpx_bin}${RESET}"
    echo ""

    start_spinner "Running httpx probe (this may take a moment)..."

    cat "$probe_file" | "$httpx_bin" \
        -ports 80,443,8080,8000,8888 \
        -threads 200 \
        -silent \
        -follow-redirects \
        -status-code \
        -title \
        -tech-detect \
        -timeout 10 \
        -retries 2 \
        -o "$OUTPUT_DIR/subdomains_alive.txt" 2>>"$LOG_FILE"

    stop_spinner

    local alive
    alive=$(wc -l < "$OUTPUT_DIR/subdomains_alive.txt" 2>/dev/null || echo 0)

    echo ""
    success "Live hosts discovered: ${GREEN}${BOLD}${alive}${RESET}"
    info "Saved to: ${WHITE}${OUTPUT_DIR}/subdomains_alive.txt${RESET}"
    divider
}

# ─────────────────────────────────────────────────────────────────────────────
# FINAL SUMMARY REPORT
# ─────────────────────────────────────────────────────────────────────────────
print_summary() {
    local domain="$1"
    local start_time="$2"
    local end_time
    end_time=$(date +%s)
    local duration=$(( end_time - start_time ))
    local minutes=$(( duration / 60 ))
    local seconds=$(( duration % 60 ))

    echo ""
    echo -e "${CYAN}  ╔══════════════════════════════════════════════════════════════════╗${RESET}"
    echo -e "${CYAN}  ║${RESET}${BOLD}${WHITE}               📊  RECON2026 — FINAL SUMMARY REPORT              ${RESET}${CYAN}║${RESET}"
    echo -e "${CYAN}  ╠══════════════════════════════════════════════════════════════════╣${RESET}"
    echo -e "${CYAN}  ║${RESET}  ${DIM}Target Domain  :${RESET}  ${WHITE}${BOLD}${domain}${RESET}"

    # File stats
    local total_raw sub_count alive_count resolved_count
    total_raw=$(cat "$TEMP_DIR"/*.txt 2>/dev/null | wc -l || echo 0)
    sub_count=$(wc -l < "$OUTPUT_DIR/subdomains.txt" 2>/dev/null || echo 0)
    alive_count=$(wc -l < "$OUTPUT_DIR/subdomains_alive.txt" 2>/dev/null || echo 0)
    resolved_count=$(wc -l < "$OUTPUT_DIR/subdomains_resolved.txt" 2>/dev/null || echo 0)

    echo -e "${CYAN}  ║${RESET}  ${DIM}Raw Results    :${RESET}  ${YELLOW}${total_raw}${RESET} (before dedup)"
    echo -e "${CYAN}  ║${RESET}  ${DIM}Unique Subs    :${RESET}  ${GREEN}${sub_count}${RESET} → subdomains.txt"
    [[ -f "$OUTPUT_DIR/subdomains_resolved.txt" ]] && \
    echo -e "${CYAN}  ║${RESET}  ${DIM}DNS Resolved   :${RESET}  ${GREEN}${resolved_count}${RESET} → subdomains_resolved.txt"
    echo -e "${CYAN}  ║${RESET}  ${DIM}Live Hosts     :${RESET}  ${GREEN}${BOLD}${alive_count}${RESET} → subdomains_alive.txt"
    echo -e "${CYAN}  ║${RESET}  ${DIM}Time Elapsed   :${RESET}  ${WHITE}${minutes}m ${seconds}s${RESET}"
    echo -e "${CYAN}  ║${RESET}  ${DIM}Output Dir     :${RESET}  ${WHITE}${OUTPUT_DIR}/${RESET}"
    echo -e "${CYAN}  ╠══════════════════════════════════════════════════════════════════╣${RESET}"
    echo -e "${CYAN}  ║${RESET}  ${DIM}Output Files:${RESET}"
    echo -e "${CYAN}  ║${RESET}   ${GREEN}✔${RESET}  subdomains.txt          — All unique subdomains"
    [[ -f "$OUTPUT_DIR/subdomains_resolved.txt" ]] && \
    echo -e "${CYAN}  ║${RESET}   ${GREEN}✔${RESET}  subdomains_resolved.txt — DNS-resolved subdomains"
    echo -e "${CYAN}  ║${RESET}   ${GREEN}✔${RESET}  subdomains_alive.txt    — Live HTTP/S hosts"
    echo -e "${CYAN}  ║${RESET}   ${DIM}✦${RESET}  recon2026.log           — Full operation log"
    echo -e "${CYAN}  ╠══════════════════════════════════════════════════════════════════╣${RESET}"
    echo -e "${CYAN}  ║${RESET}  ${DIM}Author  :${RESET}  ${MAGENTA}Nipun Dillshan Senevirathne${RESET}"
    echo -e "${CYAN}  ╚══════════════════════════════════════════════════════════════════╝${RESET}"
    echo ""
    success "${BOLD}Recon completed successfully! Happy hunting! 🎯${RESET}"
    echo ""
}

# ─────────────────────────────────────────────────────────────────────────────
# INTERRUPT HANDLER
# ─────────────────────────────────────────────────────────────────────────────
cleanup_on_exit() {
    echo ""
    stop_spinner
    warn "Interrupted! Cleaning up..."
    # Kill all background jobs
    jobs -p | xargs kill 2>/dev/null
    echo ""
    exit 130
}
trap cleanup_on_exit INT TERM

# ─────────────────────────────────────────────────────────────────────────────
# MAIN
# ─────────────────────────────────────────────────────────────────────────────
main() {
    print_banner
    check_tools

    echo ""
    echo -e "${CYAN}  ════════════════════════════════════════════════════════════════════${RESET}"
    echo -e "${WHITE}${BOLD}                         TARGET CONFIGURATION${RESET}"
    echo -e "${CYAN}  ════════════════════════════════════════════════════════════════════${RESET}"
    echo ""

    # Get domain input
    if [[ -n "$1" ]]; then
        DOMAIN="$1"
    else
        echo -ne "  ${YELLOW}Enter target domain ${DIM}(e.g. example.com)${RESET}${YELLOW}: ${RESET}"
        read -r DOMAIN
    fi

    # Validate domain
    DOMAIN="${DOMAIN,,}"
    DOMAIN="${DOMAIN#http://}"
    DOMAIN="${DOMAIN#https://}"
    DOMAIN="${DOMAIN%%/*}"

    if [[ -z "$DOMAIN" ]]; then
        error "No domain provided. Exiting."
        exit 1
    fi

    if ! echo "$DOMAIN" | grep -qP "^[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z]{2,})+$"; then
        error "Invalid domain format: ${DOMAIN}"
        exit 1
    fi

    echo ""
    info "Target: ${WHITE}${BOLD}${DOMAIN}${RESET}"
    info "Started: ${WHITE}$(date)${RESET}"
    echo ""

    # Optional: GitHub token for github-subdomains
    if [[ -z "$GITHUB_TOKEN" ]]; then
        echo -ne "  ${DIM}GitHub Token (optional, press Enter to skip): ${RESET}"
        read -r -s GITHUB_TOKEN
        echo ""
    fi

    # Optional: Chaos API key
    if [[ -z "$CHAOS_KEY" ]]; then
        echo -ne "  ${DIM}Chaos API Key (optional, press Enter to skip): ${RESET}"
        read -r -s CHAOS_KEY
        echo ""
    fi

    START_TIME=$(date +%s)

    setup_output_dir "$DOMAIN"
    enumerate_subdomains "$DOMAIN"
    deduplicate_and_save "$DOMAIN"
    dns_resolve "$DOMAIN"
    probe_live_hosts
    print_summary "$DOMAIN" "$START_TIME"

    # Cleanup temp
    rm -rf "$TEMP_DIR"
}

main "$@"
