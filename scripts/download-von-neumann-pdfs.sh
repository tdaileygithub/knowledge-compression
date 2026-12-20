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

# Canonical Paper & Lecture PDFs (29)
download_pdf "https://projecteuclid.org/journals/bulletin-of-the-american-mathematical-society/volume-60/issue-6/The-theory-of-dynamic-programming/bams/1183519147.pdf" "von_neumann_1976_richard_bellman.pdf"
download_pdf "https://www.rand.org/content/dam/rand/pubs/reports/2006/R1538.pdf" "von_neumann_1978_nash_lemke.pdf"
download_pdf "https://cowles.yale.edu/sites/default/files/files/pub/d02/d0216-r.pdf" "von_neumann_1983_herbert_scarf.pdf"
download_pdf "https://www.ams.org/bull/1958-64-05/S0002-9904-1958-10224-4/S0002-9904-1958-10224-4.pdf" "von_neumann_1984_ralph_gomory.pdf"
download_pdf "https://nvlpubs.nist.gov/nistpubs/jres/69B/jresv69Bn1-2p125_A1b.pdf" "von_neumann_1985_jack_edmonds.pdf"
download_pdf "https://www.nobelprize.org/uploads/2018/06/arrow-lecture.pdf" "von_neumann_1986_kenneth_arrow.pdf"
download_pdf "https://www.nobelprize.org/uploads/2018/06/markowitz-lecture.pdf" "von_neumann_1989_harry_markowitz.pdf"
download_pdf "https://people.eecs.berkeley.edu/~luca/cs172/karp.pdf" "von_neumann_1990_richard_karp.pdf"
download_pdf "https://nvlpubs.nist.gov/nistpubs/jres/049/4/V49.N04.A05.pdf" "von_neumann_1992_hoffman_wolfe.pdf"
download_pdf "https://sites.math.washington.edu/~rtr/papers/rtr179-CVaR1.pdf" "von_neumann_1999_tyrrell_rockafellar.pdf"
download_pdf "http://www.columbia.edu/~ww2040/framechno.pdf" "von_neumann_2001_ward_whitt.pdf"
download_pdf "https://www2.isye.gatech.edu/~nemirovs/Lect_IPM.pdf" "von_neumann_2003_nemirovski_todd.pdf"
download_pdf "https://projecteuclid.org/journals/annals-of-applied-probability/volume-10/issue-1/Brownian-models-of-open-processing-networks-canonical-representation-of-workload/aoap/1019737665.pdf" "von_neumann_2004_michael_harrison.pdf"
download_pdf "https://www.nobelprize.org/uploads/2018/06/aumann-lecture.pdf" "von_neumann_2005_robert_aumann.pdf"
download_pdf "https://homepages.cwi.nl/~lex/files/dict.pdf" "von_neumann_2006_grotschel_lovasz_schrijver.pdf"
download_pdf "http://www.statslab.cam.ac.uk/~frank/rate.pdf" "von_neumann_2008_frank_kelly.pdf"
download_pdf "https://web.stanford.edu/~yyye/nonsymmhsdimp.pdf" "von_neumann_2009_nesterov_ye.pdf"
download_pdf "https://web.stanford.edu/~glynn/papers/1996/G96.pdf" "von_neumann_2010_asmussen_glynn.pdf"
download_pdf "https://www.pnas.org/doi/pdf/10.1073/pnas.0702634104" "von_neumann_2013_michel_balinski.pdf"
download_pdf "https://www.laas.fr/~lasserre/siamjo.pdf" "von_neumann_2015_chvatal_lasserre.pdf"
download_pdf "https://arxiv.org/pdf/0704.0405.pdf" "von_neumann_2016_reiman_williams.pdf"
download_pdf "https://www.ams.org/journals/mcom/1980-35-151/S0025-5718-1980-0572855-7/S0025-5718-1980-0572855-7.pdf" "von_neumann_2017_goldfarb_nocedal.pdf"
download_pdf "https://arxiv.org/pdf/1010.5445.pdf" "von_neumann_2019_bertsimas_pang.pdf"
download_pdf "https://people.orie.cornell.edu/aslewis/publications/icm.pdf" "von_neumann_2020_adrian_lewis.pdf"
download_pdf "https://arxiv.org/pdf/2101.02498.pdf" "von_neumann_2021_alexander_shapiro.pdf"
download_pdf "https://arxiv.org/pdf/2012.03582.pdf" "von_neumann_2022_vijay_vazirani.pdf"
download_pdf "https://eccc.weizmann.ac.il/report/2005/115/download/" "von_neumann_2023_papadimitriou_yannakakis.pdf"
download_pdf "https://www.optimization-online.org/DB_FILE/2009/03/2263.pdf" "von_neumann_2025_renato_monteiro.pdf"
download_pdf "https://www2.isye.gatech.edu/~nemirovs/RobustConvexOptimization.pdf" "von_neumann_2026_aharon_ben_tal.pdf"

# Lecture & Presentation Slide Decks (10)
download_pdf "https://www.cs.cornell.edu/courses/cs4820/2018sp/lectures/lec13.pdf" "von_neumann_1985_jack_edmonds_slides.pdf"
download_pdf "https://see.stanford.edu/materials/icspcs103/26-NP-Completeness.pdf" "von_neumann_1990_richard_karp_slides.pdf"
download_pdf "https://www.diism.unisi.it/~gianni/OR/EURO_2004_files/Lecture2.pdf" "von_neumann_1995_egon_balas_slides.pdf"
download_pdf "https://www2.isye.gatech.edu/~nemirovs/LMCOTR2025.pdf" "von_neumann_2003_nemirovski_todd_slides.pdf"
download_pdf "https://web.stanford.edu/~yyye/MS&E310-IPM1.pdf" "von_neumann_2009_nesterov_ye_slides.pdf"
download_pdf "https://www.andrew.cmu.edu/user/gc0v/LecCIRCP.pdf" "von_neumann_2011_gerard_cornuejols_slides.pdf"
download_pdf "https://www.math.ucsd.edu/~williams/sspn.pdf" "von_neumann_2016_reiman_williams_slides.pdf"
download_pdf "https://web.mit.edu/dimitrib/www/NDP_Overview.pdf" "von_neumann_2018_bertsekas_tsitsiklis_slides.pdf"
download_pdf "https://people.orie.cornell.edu/aslewis/slides/beer-sheva18.pdf" "von_neumann_2020_adrian_lewis_slides.pdf"
download_pdf "https://www2.isye.gatech.edu/~nemirovs/Lectures_RO.pdf" "von_neumann_2026_aharon_ben_tal_slides.pdf"

echo "---"
if [ "${#FAILED[@]}" -eq 0 ]; then
  echo "All 39 PDFs (29 papers + 10 slide decks) downloaded successfully."
else
  echo "Failed (${#FAILED[@]}):"
  printf '  %s\n' "${FAILED[@]}"
  exit 1
fi
