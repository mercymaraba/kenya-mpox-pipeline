Policy Brief: Translating East Africa Mpox Surveillance into Health Technology Assessment (HTA) Priorities

Prepared by: Mercy Jerobon Maraba
Repository: github.com/mercymaraba/kenya-mpox-pipeline
Data Window: July 1, 2024 – April 26, 2026 (WHO surveillance data via Our World in Data, owid-monkeypox-data.csv)

Executive Summary

Between July 2024 and April 2026, reported cumulative mpox incidence varied nearly forty-fold across East Africa: 17.02 cases per 100,000 in Uganda (8,512 cases; 50.0M population), 1.97 per 100,000 in Kenya (1,112 cases; 56.4M population), and 0.44 per 100,000 in Tanzania (304 cases; 68.6M population). Combining spatial burden mapping with time-varying reproduction number (\(R_{t}\)) monitoring gives health technology assessment (HTA) teams the upstream epidemiological evidence needed to decide where targeted diagnostics, isolation capacity, and vaccination evaluations should be prioritized first.

Scope Note: Upstream Evidence vs. Full Economic Evaluation

This brief synthesizes epidemiological modeling and burden-of-disease inputs from kenya-mpox-pipeline. It does not report a completed cost-effectiveness analysis or incremental cost-effectiveness ratio (ICER); instead, it defines the surveillance parameters and decision framework required to build one for Kenya.

Key Epidemiological Findings

• Cross-border incidence gradient: Population-standardized mapping (east_africa_mpox_map-2.png) shows Uganda carrying roughly 8.6 times Kenya's cumulative incidence per 100,000 and 38.7 times Tanzania's, highlighting the importance of border-corridor surveillance rather than uniform national deployment.
• Transmission momentum (\(R_{t}\)): Using the Cori renewal-equation framework in EpiEstim (parametric serial interval: mean = 8.5 days, SD = 5.0 days) on weekly totals shared equally across days, with a 14-day sliding window (kenya_mpox_rt_estimate-2.png), Kenya's \(R_{t}\) oscillated around the epidemic threshold of \(R_t = 1.0\), signaling intermittent clusters where rapid case detection can interrupt onward spread.

Recommended HTA Evaluation Framework for Kenya

1. Define competing comparators: Evaluate targeted deployment (point-of-entry PCR screening, contact tracing, and ring vaccination in high-risk border counties) against routine passive surveillance and facility-based case management.
2. Parameterize local costs: Collect Kenyan health-system unit costs covering PCR reagents and sample transport, lab turnaround staffing, isolation bed-days, personal protective equipment, vaccine procurement, and cold-chain delivery.
3. Select health outcomes: Pair confirmed cases and deaths averted with disability-adjusted life years (DALYs) averted over a defined outbreak horizon.
4. Run uncertainty and sensitivity analyses: Propagate the 95% credible intervals from EpiEstim alongside serial-interval uncertainty and reporting-delay adjustments into probabilistic sensitivity analyses before setting reimbursement or procurement thresholds.

Data Limitations

• Routine surveillance feeds reflect confirmed and reported cases, which can undercount mild infections and introduce reporting lags.
• Parametric serial interval assumptions (mean = 8.5 days, SD = 5.0 days) should be re-tested against local empirical transmission-pair or clade-specific estimates as Kenyan line-list data mature.
