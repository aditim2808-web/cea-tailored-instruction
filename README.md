# Cost-Effectiveness Analysis: Tailored Instruction Programmes

A comparison of three J-PAL-evaluated programmes in India and Kenya on one metric: cost per 0.1 standard deviation (SD) of learning gain. Lower is better.

## Question

Which programme gives the most learning per dollar, and is it the one with the largest effect?

## Results

| Programme | Effect | Cost per child | Cost per 0.1 SD |
|---|---|---|---|
| Kenya Tracking | 0.18 SD | $0.52 (implied) | **$0.29** |
| Balsakhi, India | 0.28 SD | $9.13 (implied) | **$3.26** |
| TaRL, government-led, India: $10 per child | 0.15 SD (Hindi only) | $10.00 | **$6.67** |
| TaRL: Andhra Pradesh cost, no extra school hour | 0.15 SD (Hindi only) | $17.01 (₹1,108) | **$11.34** |
| TaRL: Andhra Pradesh cost, with extra school hour | 0.15 SD (Hindi only) | $35.26 (₹2,296) | **$23.51** |

![Cost per 0.1 SD by programme](outputs/cea_plot.png)

- Balsakhi has the largest effect but is not the most cost-effective. Tracking in Kenya is about 11 times cheaper per unit of learning.
- TaRL is the most expensive of the three in each scenario tested. It would need to cost less than about $4.89 per child to do better than Balsakhi. J-PAL says TaRL "often" costs less than $10, so this is possible.

## Method

`cost per 0.1 SD = cost per child / (effect size / 0.1)`

- **Kenya and Balsakhi:** J-PAL publishes the ratio directly. The cost per child shown is implied by the ratio.
- **TaRL:** no cost was found for the Haryana trial that gives the 0.15 SD effect, so three cost scenarios are used. Rupees are converted at ₹65.12 per US dollar, the 2017 average.

## Sensitivity

With costs 20% higher and effects 20% lower for every programme, the order does not change: Kenya $0.44, Balsakhi $4.89, TaRL $10.00 to $35.26.

![Baseline and pessimistic cases](outputs/sensitivity_plot.png)

The cost source matters more than this test. The original Balsakhi study reports $2.25 per child per year, which gives about $0.80 per 0.1 SD. Kenya is still cheaper, but by about 3 times instead of 11.

## Limitations

1. The TaRL costs are not from the Haryana trial. The Andhra Pradesh costs are modelled and include the value of people's time, so they are not fully comparable with J-PAL's ratios.
2. The Kenya ratio assumes the extra teacher is already in place. Both the tracking schools and the comparison schools had received funds for one.
3. Effects come from specific places and years, and may not apply elsewhere.
4. Test scores are the only outcome.
5. Three programmes is a small set. The results are illustrative, not a definitive ranking.

## Files

- `01_cea_analysis.R`: inputs, calculations and charts
- `outputs/cea_results.csv`, `outputs/cea_sensitivity.csv`: results
- `outputs/cea_plot.png`, `outputs/sensitivity_plot.png`: charts

Run `Rscript 01_cea_analysis.R` from the repository root. It needs the `tidyverse` package and was tested on R 4.3.3.

## Sources

- J-PAL, [Tailoring instruction to students' learning levels to increase learning](https://www.povertyactionlab.org/policy-insight/tailoring-instruction-students-learning-levels-increase-learning): Kenya and Balsakhi ratios and effects
- J-PAL, [Teaching at the Right Level to accelerate learning](https://www.povertyactionlab.org/evidence-effect/teaching-at-the-right-level): TaRL general cost
- Banerjee et al. (2016), [Mainstreaming an Effective Intervention](https://www.nber.org/papers/w22746): TaRL effect in Haryana
- Copenhagen Consensus, [Andhra Pradesh Priorities: Education](https://copenhagenconsensus.com/publication/andhra-pradesh-priorities-education-sunay-policy-advisory): TaRL cost scenarios
- Banerjee, Cole, Duflo and Linden (2007), Remedying Education: Balsakhi trial and the $2.25 cost
- Duflo, Dupas and Kremer (2011), Peer Effects, Teacher Incentives, and the Impact of Tracking: Kenya trial

## Revision note

An earlier version used costs of $42 (Balsakhi), $80 (Kenya) and $10 with a 0.21 SD effect (TaRL), and ranked TaRL first. Those inputs could not be traced to the sources above. They have been replaced, and the ranking has changed.

**Last updated: December 27, 2026**
