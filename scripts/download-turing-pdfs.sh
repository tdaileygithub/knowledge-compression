#!/usr/bin/env bash
set -uo pipefail

PDF_DIR="${1:-static/pdfs}"
CONNECT_TIMEOUT="${CONNECT_TIMEOUT:-10}"
MAX_TIME="${MAX_TIME:-30}"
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

  local code
  code="$(curl -sSL --connect-timeout "${CONNECT_TIMEOUT}" --max-time "${MAX_TIME}" -A "Mozilla/5.0" -w "%{http_code}" "${url}" -o "${out}" || echo "TIMEOUT/ERR")"
  if [ "${code}" = "200" ] && head -c 4 "${out}" | grep -q '%PDF'; then
    echo "[OK]   ${out}"
  else
    rm -f "${out}"
    echo "[FAIL] ${out} (HTTP ${code}) <- ${url}"
    FAILED+=("${filename} (HTTP ${code}) <- ${url}")
  fi
}

# Canonical Paper & Turing Lecture PDFs (41)
download_pdf "https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1966-The%20synthesis%20of%20algorithmic%20systems.pdf" "turing_1966_alan_perlis.pdf"
download_pdf "https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1967-Computers%20then%20and%20now.pdf" "turing_1967_maurice_wilkes.pdf"
download_pdf "https://archive.org/download/bstj29-2-147/bstj29-2-147.pdf" "turing_1968_richard_hamming.pdf"
download_pdf "https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1969-Form%20and%20content%20in%20computer%20science.pdf" "turing_1969_marvin_minsky.pdf"
download_pdf "https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1970-Some%20comments%20from%20a%20numerical%20analyst.pdf" "turing_1970_james_wilkinson.pdf"
download_pdf "https://www-formal.stanford.edu/jmc/recursive.pdf" "turing_1971_john_mccarthy.pdf"
download_pdf "https://www.cs.utexas.edu/users/EWD/ewd03xx/EWD340.PDF" "turing_1972_edsger_dijkstra.pdf"
download_pdf "https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1973-The%20programmer%20as%20navigator.pdf" "turing_1973_charles_bachman.pdf"
download_pdf "https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1974-Computer%20programming%20as%20an%20art.pdf" "turing_1974_donald_knuth.pdf"
download_pdf "https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1975-Computer%20science%20as%20empirical%20inquiry_%20symbols%20and%20search-.pdf" "turing_1975_allen_newell_herbert_simon.pdf"
download_pdf "https://raw.githubusercontent.com/CMU-HoTT/scott/main/pdfs/1959-Rabin-Scott-finite-automata.pdf" "turing_1976_rabin_scott.pdf"
download_pdf "https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1977-Can%20programming%20be%20liberated%20from%20the%20von%20Neumann%20style___%20a%20functional%20style%20and%20its%20algebra%20of%20programs.pdf" "turing_1977_john_backus.pdf"
download_pdf "https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1978-The%20paradigms%20of%20programming.pdf" "turing_1978_robert_floyd.pdf"
download_pdf "https://raw.githubusercontent.com/pyzh/ref/master/APL/a1979-iverson-Notation%20as%20a%20Tooll%20of%20Thought.pdf" "turing_1979_kenneth_iverson.pdf"
download_pdf "https://raw.githubusercontent.com/papers-we-love/papers-we-love/main/comp_sci_fundamentals_and_history/axiomatic-basis-computer-programming.pdf" "turing_1980_tony_hoare.pdf"
download_pdf "https://www.seas.upenn.edu/~zives/03f/cis550/codd.pdf" "turing_1981_edgar_codd.pdf"
download_pdf "https://www.cs.toronto.edu/~sacook/homepage/1971.pdf" "turing_1982_stephen_cook.pdf"
download_pdf "https://people.eecs.berkeley.edu/~brewer/cs262/unix.pdf" "turing_1983_thompson_ritchie.pdf"
download_pdf "https://raw.githubusercontent.com/sysprv/demo-corporate-documentation-public/master/Niklaus%20Wirth%20-%20A%20Plea%20for%20Lean%20Software.pdf" "turing_1984_niklaus_wirth.pdf"
download_pdf "https://www.cl.cam.ac.uk/techreports/UCAM-CL-TR-574.pdf" "turing_1988_ivan_sutherland.pdf"
download_pdf "https://people.eecs.berkeley.edu/~wkahan/ieee754status/IEEE754.PDF" "turing_1989_william_kahan.pdf"
download_pdf "https://arxiv.org/pdf/2011.02455.pdf" "turing_1992_butler_lampson.pdf"
download_pdf "https://mas.cs.umass.edu/Documents/Erman_Hearsay80.pdf" "turing_1994_feigenbaum_reddy.pdf"
download_pdf "https://arxiv.org/pdf/cs/9911005.pdf" "turing_1998_jim_gray.pdf"
download_pdf "http://worrydream.com/refs/Brooks-NoSilverBullet.pdf" "turing_1999_frederick_brooks.pdf"
download_pdf "https://people.csail.mit.edu/rivest/Rsapaper.pdf" "turing_2002_rivest_shamir_adleman.pdf"
download_pdf "http://www.mprove.de/diplom/gui/Kay72a.pdf" "turing_2003_alan_kay.pdf"
download_pdf "https://www.cs.princeton.edu/courses/archive/fall06/cos561/papers/cerf74.pdf" "turing_2004_cerf_kahn.pdf"
download_pdf "https://pages.cs.wisc.edu/~remzi/Naur.pdf" "turing_2005_peter_naur.pdf"
download_pdf "http://www.bitsavers.org/pdf/xerox/parc/techReports/CSL-79-11_Alto_A_Personal_Computer.pdf" "turing_2009_charles_thacker.pdf"
download_pdf "https://ftp.cs.ucla.edu/pub/stat_ser/r42-reprint.pdf" "turing_2011_judea_pearl.pdf"
download_pdf "https://lamport.azurewebsites.net/pubs/time-clocks.pdf" "turing_2013_leslie_lamport.pdf"
download_pdf "https://www.vldb.org/conf/2005/papers/p553-stonebraker.pdf" "turing_2014_michael_stonebraker.pdf"
download_pdf "https://ee.stanford.edu/~hellman/publications/24.pdf" "turing_2015_diffie_hellman.pdf"
download_pdf "https://www2.eecs.berkeley.edu/Pubs/TechRpts/2014/Archive/EECS-2014-146.pdf" "turing_2017_hennessy_patterson.pdf"
download_pdf "https://hal.science/hal-04206682/file/Lecun2015.pdf" "turing_2018_bengio_hinton_lecun.pdf"
download_pdf "https://cr.yp.to/bib/1975/aho.pdf" "turing_2020_aho_ullman.pdf"
download_pdf "https://www.netlib.org/utk/people/JackDongarra/PAPERS/hpl.pdf" "turing_2021_jack_dongarra.pdf"
download_pdf "https://arxiv.org/pdf/1710.09780.pdf" "turing_2023_avi_wigderson.pdf"
download_pdf "http://incompleteideas.net/papers/sutton-88.pdf" "turing_2024_barto_sutton.pdf"
download_pdf "https://arxiv.org/pdf/2003.06557.pdf" "turing_2025_bennett_brassard.pdf"

# Turing Lecture Presentation Slide Decks (4)
download_pdf "https://people.csail.mit.edu/rivest/pubs/ARS03.rivest-slides.pdf" "turing_2002_rivest_shamir_adleman_slides.pdf"
download_pdf "https://www.vldb.org/2015/wp-content/uploads/2015/09/stonebraker.pdf" "turing_2014_michael_stonebraker_slides.pdf"
download_pdf "https://iscaconf.org/isca2018/docs/HennessyPattersonTuringLectureISCA4June2018.pdf" "turing_2017_hennessy_patterson_slides.pdf"
download_pdf "https://rse.org.uk/wp-content/uploads/2021/08/Hintons-Presentation_20190718.pdf" "turing_2018_bengio_hinton_lecun_slides.pdf"

echo "---"
if [ "${#FAILED[@]}" -eq 0 ]; then
  echo "All 45 PDFs (41 papers + 4 slide decks) downloaded successfully."
else
  echo "Failed (${#FAILED[@]}):"
  printf '  %s\n' "${FAILED[@]}"
  exit 1
fi
