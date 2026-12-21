#!/usr/bin/env bash
set -uo pipefail

PDF_DIR="${1:-static/pdfs}"
CONNECT_TIMEOUT="${CONNECT_TIMEOUT:-15}"
MAX_TIME="${MAX_TIME:-60}"
RETRIES="${RETRIES:-3}"
RETRY_DELAY="${RETRY_DELAY:-3}"
mkdir -p "${PDF_DIR}"

FAILED=()

download_pdf() {
  local url="$1"
  local filename="$2"
  local out="${PDF_DIR}/${filename}"

  if [ -s "${out}" ] && head -c 4 "${out}" | grep -q '%PDF'; then
    echo "[SKIP] ${out} (already exists)"
    return 0
  fi

  local attempt=1
  local code="ERR"
  while [ "${attempt}" -le "${RETRIES}" ]; do
    code="$(curl -sSL \
      --connect-timeout "${CONNECT_TIMEOUT}" \
      --max-time "${MAX_TIME}" \
      --retry "${RETRIES}" \
      --retry-delay "${RETRY_DELAY}" \
      --retry-connrefused \
      -A "Mozilla/5.0" \
      -w "%{http_code}" \
      "${url}" -o "${out}" || echo "TIMEOUT/ERR")"

    if [ "${code}" = "200" ] && [ -s "${out}" ] && head -c 4 "${out}" | grep -q '%PDF'; then
      echo "[OK]   ${out}"
      return 0
    fi

    rm -f "${out}"
    if [ "${attempt}" -lt "${RETRIES}" ]; then
      echo "[RETRY ${attempt}/${RETRIES}] ${out} (HTTP ${code}) <- ${url}"
      sleep "${RETRY_DELAY}"
    fi
    attempt=$((attempt + 1))
  done

  echo "[FAIL] ${out} (HTTP ${code}) <- ${url}"
  FAILED+=("${filename} (HTTP ${code}) <- ${url}")
}

# Canonical Paper & Lecture PDFs (30)
download_pdf "https://pmc.ncbi.nlm.nih.gov/articles/PMC1063639/pdf/" "von_neumann_1976_richard_bellman.pdf"
download_pdf "https://pmc.ncbi.nlm.nih.gov/articles/PMC1063129/pdf/" "von_neumann_1978_nash_lemke.pdf"
download_pdf "https://elischolar.library.yale.edu/cgi/viewcontent.cgi?article=1448&context=cowles-discussion-paper-series" "von_neumann_1983_herbert_scarf.pdf"
download_pdf "https://pmc.ncbi.nlm.nih.gov/articles/PMC529486/pdf/" "von_neumann_1984_ralph_gomory.pdf"
download_pdf "https://nvlpubs.nist.gov/nistpubs/jres/69B/jresv69Bn1-2p125_A1b.pdf" "von_neumann_1985_jack_edmonds.pdf"
download_pdf "https://www.nobelprize.org/uploads/2018/06/arrow-lecture.pdf" "von_neumann_1986_kenneth_arrow.pdf"
download_pdf "https://www.nobelprize.org/uploads/2018/06/markowitz-lecture.pdf" "von_neumann_1989_harry_markowitz.pdf"
download_pdf "https://web.stanford.edu/class/cs97si/02-karp.pdf" "von_neumann_1990_richard_karp.pdf"
download_pdf "https://nvlpubs.nist.gov/nistpubs/jres/049/4/V49.N04.A05.pdf" "von_neumann_1992_hoffman_wolfe.pdf"
download_pdf "https://hal.science/hal-00078877/document" "von_neumann_1995_egon_balas.pdf"
download_pdf "https://sites.math.washington.edu/~rtr/papers/rtr179-CVaR1.pdf" "von_neumann_1999_tyrrell_rockafellar.pdf"
download_pdf "http://www.columbia.edu/~ww2040/framechno.pdf" "von_neumann_2001_ward_whitt.pdf"
download_pdf "https://www2.isye.gatech.edu/~nemirovs/Lect_IPM.pdf" "von_neumann_2003_nemirovski_todd.pdf"
download_pdf "https://arxiv.org/pdf/math/0610352.pdf" "von_neumann_2004_michael_harrison.pdf"
download_pdf "https://www.nobelprize.org/uploads/2018/06/aumann-lecture.pdf" "von_neumann_2005_robert_aumann.pdf"
download_pdf "https://homepages.cwi.nl/~lex/files/dict.pdf" "von_neumann_2006_grotschel_lovasz_schrijver.pdf"
download_pdf "http://www.statslab.cam.ac.uk/~frank/rate.pdf" "von_neumann_2008_frank_kelly.pdf"
download_pdf "https://web.stanford.edu/~yyye/nonsymmhsdimp.pdf" "von_neumann_2009_nesterov_ye.pdf"
download_pdf "https://web.stanford.edu/~glynn/papers/1996/G96.pdf" "von_neumann_2010_asmussen_glynn.pdf"
download_pdf "https://hal.science/hal-01304043v1/document" "von_neumann_2013_michel_balinski.pdf"
download_pdf "https://arxiv.org/pdf/1808.03446.pdf" "von_neumann_2015_chvatal_lasserre.pdf"
download_pdf "https://arxiv.org/pdf/0704.0405.pdf" "von_neumann_2016_reiman_williams.pdf"
download_pdf "https://arxiv.org/pdf/1606.04838.pdf" "von_neumann_2017_goldfarb_nocedal.pdf"
download_pdf "https://arxiv.org/pdf/1010.5445.pdf" "von_neumann_2019_bertsimas_pang.pdf"
download_pdf "https://arxiv.org/pdf/1304.1198.pdf" "von_neumann_2020_adrian_lewis.pdf"
download_pdf "https://arxiv.org/pdf/2101.02498.pdf" "von_neumann_2021_alexander_shapiro.pdf"
download_pdf "https://arxiv.org/pdf/2012.03582.pdf" "von_neumann_2022_vijay_vazirani.pdf"
download_pdf "https://arxiv.org/pdf/1909.03210.pdf" "von_neumann_2023_papadimitriou_yannakakis.pdf"
download_pdf "https://arxiv.org/pdf/1509.02255.pdf" "von_neumann_2025_renato_monteiro.pdf"
download_pdf "https://arxiv.org/pdf/1402.6361.pdf" "von_neumann_2026_aharon_ben_tal.pdf"

# Lecture & Presentation Slide Decks (9)
download_pdf "https://math.mit.edu/~goemans/18433S09/matching-nonbip.pdf" "von_neumann_1985_jack_edmonds_slides.pdf"
download_pdf "https://www.cs.princeton.edu/courses/archive/spring20/cos226/lectures/84Intractability2.pdf" "von_neumann_1990_richard_karp_slides.pdf"
download_pdf "https://www2.isye.gatech.edu/~nemirovs/LMCOTR2025.pdf" "von_neumann_2003_nemirovski_todd_slides.pdf"
download_pdf "https://pages.cs.wisc.edu/~yudongchen/courses/726-Spring2023/lectures/lec9-10.pdf" "von_neumann_2009_nesterov_ye_slides.pdf"
download_pdf "https://www.andrew.cmu.edu/user/gc0v/Cornuejols-multi-row.pdf" "von_neumann_2011_gerard_cornuejols_slides.pdf"
download_pdf "https://mathweb.ucsd.edu/~williams/SPN_Melb_Lectures_06_1.pdf" "von_neumann_2016_reiman_williams_slides.pdf"
download_pdf "https://web.mit.edu/dimitrib/www/RLTopics_2024_Lect1.pdf" "von_neumann_2018_bertsekas_tsitsiklis_slides.pdf"
download_pdf "https://people.orie.cornell.edu/aslewis/talks/Beersheva18.pdf" "von_neumann_2020_adrian_lewis_slides.pdf"
download_pdf "https://web.stanford.edu/class/ee364b/lectures/robust_slides.pdf" "von_neumann_2026_aharon_ben_tal_slides.pdf"

echo "---"
if [ "${#FAILED[@]}" -eq 0 ]; then
  echo "All 39 PDFs (30 papers + 9 slide decks) downloaded successfully."
else
  echo "Failed (${#FAILED[@]}):"
  printf '  %s\n' "${FAILED[@]}"
  exit 1
fi
