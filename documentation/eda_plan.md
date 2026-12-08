# EDA plan: descriptive problem statement

Prepared 2026-12-08. No analysis has been run yet.

> For the California Legislature and legislatures in other states deciding whether to keep, repeal, or adopt an 8:30 a.m. minimum high school start time, did the teen share in 6–9 a.m. crashes (the percentage aged 16–18 among drivers aged 16–18 or 25–64 in police-reported fatal and injury crashes) fall from the before period to the after period by more than one standard deviation of the before-period monthly share? Each row is one driver in one police-reported California fatal or injury crash on a school-month weekday, and the answer gives lawmakers the change in percentage points compared with the before-period monthly swing.

## Data and variables

The data is `data/processed/drivers.rds`, with variables as defined in `documentation/codebook.md`. All sub-questions use the same rows unless a row says otherwise:
- `school_month` is TRUE (school-month weekdays).
- `period` is Before or After.
- `age_group` is 16–18 or 25–64.

**Teen share** = the mean of `teen` × 100, a percentage among drivers aged 16–18 or 25–64. "6–9 a.m." is `window` = Morning (6:00–8:59). Drivers with an unknown crash time have no window, so they are not in the morning share.

**"Before-period monthly share"** is read here as the statewide morning teen share in each of the 27 before-period school months (3 school years × 9 months). Its standard deviation is the "monthly swing." Change this reading if you meant county-month shares.

## Privacy

`county` results are published only for counties or groups of counties with at least 5 teen drivers in each cell, per CLAUDE.md. Every share will be reported with the number of drivers behind it.

## Sub-questions

| # | Sub-question | Type | Variables involved | Summary or comparison that would answer it | Chart form | Serves (words in the statement) | What I expect | What I found |
|---|---|---|---|---|---|---|---|---|
| 1 | How many drivers are aged 16–18, 25–64, other ages, or of unknown age among drivers in police-reported fatal and injury crashes on school-month weekdays? | One variable | `age_group` (all four groups, Before and After) | Counts and percentages of each age group | Bar chart of counts, labelled with percentages | "the percentage aged 16–18 among drivers aged 16–18 or 25–64"; "Each row is one driver" | 25–64 about two-thirds of drivers; 16–18 about 3–4%; unknown age about 5%; the rest other ages. | |
| 2 | At what hours of the day do these drivers' crashes happen, and how many fall in 6:00–8:59? | One variable | `hour` | Counts by hour (0–23); count and share in 6:00–8:59; count with unknown time | Bar chart (histogram) of drivers by hour, with 6:00–8:59 highlighted | "6–9 a.m. crashes" | Two peaks: a morning commute peak and a larger afternoon peak (15:00–18:59). 6:00–8:59 holds about 10–15% of drivers. | |
| 3 | How are 6–9 a.m. drivers aged 16–18 or 25–64 split across crash severity? | One variable | `severity` (morning, in-scope rows) | Counts and percentages for the four severity levels | Bar chart of counts by severity | "fatal and injury crashes" | Mostly complaint of pain and visible injury; severe injury plus fatal under 10%, fatal under 2%. | |
| 4 | What was the morning teen share in each before-period school month, and how much did it vary (the monthly swing)? | One variable | Monthly teen share (from `teen`, `school_year`, `month`), Before only | Mean, standard deviation, minimum and maximum of the 27 monthly shares; drivers behind each month | Dot plot or histogram of the 27 monthly shares, with the mean ± 1 SD marked | "one standard deviation of the before-period monthly share"; "the before-period monthly swing" | Monthly shares cluster around 4%, with a standard deviation under 1 percentage point. | |
| 5 | What is the morning teen share in the before period and in the after period? | Two variables | `teen`, `period` (morning rows) | Teen share in each period, with teen drivers and all drivers behind it; difference in percentage points | Two bars (Before, After) with counts underneath | "did the teen share in 6–9 a.m. crashes … fall from the before period to the after period"; "the change in percentage points" | A small fall, under 0.5 percentage points (the cleaning-plan counts suggest about 4.2% before and 4.1% after, so this expectation is not blind). | |
| 6 | Is the before-to-after change larger than one standard deviation of the before-period monthly share? | Two variables | Results of 4 and 5 | Change (After minus Before, in percentage points) next to 1 SD; the change expressed as a multiple of the SD; yes or no on "more than one SD" | Dot for the change on a horizontal axis, with a shaded band from −1 SD to +1 SD | "by more than one standard deviation"; "the change in percentage points compared with the before-period monthly swing" | Close to the line: a change of about 1 SD, which could fall on either side. | |
| 7 | How did the monthly morning teen share move across all 54 before- and after-period school months? | Two variables (time) | Monthly teen share, `school_year`, `month`, `period` | Monthly shares in date order, with drivers behind each; before-period mean ± 1 SD as a reference band | Line chart over time with the Before mean ± 1 SD band and a marker at July 1, 2022 | "from the before period to the after period"; "before-period monthly swing" | A visible drop after July 1, 2022, with most after-period months below the before-period mean. | |
| 8 | How did the morning teen share change from one school year to the next (2016–17 to 2018–19, 2022–23 to 2024–25)? | Two variables (time) | `teen`, `school_year` (morning rows) | Teen share and drivers in each of the 6 school years | Dot chart by school year, with a gap where 2019–20 to 2021–22 are left out | "the before period … the after period" (each made of three school years) | A step down between the periods: flat within the before years, lower and flat within the after years. | |
| 9 | Did the teen share fall because fewer teens crashed in the morning, or because more adults aged 25–64 did? | Two variables | Counts of `teen` TRUE and FALSE, `period` (morning rows) | Teen drivers and 25–64 drivers in each period, per school-month weekday; change in each count | Paired bars of the two groups' counts, Before vs After | "the percentage aged 16–18 among drivers aged 16–18 or 25–64" (the numerator and denominator of the share) | Fewer teens crashing in the morning, with drivers aged 25–64 roughly steady per school-month weekday. | |
| 10 | Is the before-to-after change the same in every calendar month of the school year? | Three variables (time) | `teen`, `period`, `month` (morning rows) | Teen share by calendar month (Sept–May) in each period; difference by month | Line chart by month, one line for Before and one for After | "monthly share"; "school-month weekday" | The change is larger in some calendar months than others (e.g. darker winter mornings or the start of the school year). | |
| 11 | Does the before-to-after change differ between fatal or severe-injury crashes and other injury crashes? | Three variables | `teen`, `period`, `severity` (grouped: fatal or severe vs other injury) | Teen share by period for each severity group, with drivers behind each | Grouped bar chart (severity group × period) | "police-reported fatal and injury crashes" | Too few fatal or severe-injury crashes with morning teen drivers to tell whether the change differs. | |
| 12 | Where in California did the morning teen share fall or rise? | Three variables (place) | `teen`, `period`, `county` (grouped where needed for privacy) | Teen share by period for each county or county group with at least 5 teen drivers per cell; change in percentage points | Dumbbell chart (Before and After dots per county or group), sorted by change | "California"; "legislatures … deciding whether to keep, repeal, or adopt" (where the law's effect shows) | The falls are concentrated in large urban counties, where most teen drivers are. | |

## Coverage check

| Kind | Sub-questions |
|---|---|
| One variable | 1, 2, 3, 4 |
| Two variables | 5, 6, 9; time: 7, 8 |
| Three variables | 11; time: 10; place: 12 |

"What I expect" is Katie's, written 2026-12-08 before any analysis was run. "What I found" is left blank for Katie.
