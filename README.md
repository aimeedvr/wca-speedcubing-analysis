[← Back to Full Portfolio](https://aimeedvr.github.io/Data-Journalism-Portfolio/)

# How Long Does It Take to Become an Elite Speedcuber—And Who’s Next?

**By Aimee Dastin**

Solving a standard 3x3x3 Rubik’s Cube in under five seconds puts a competitor in one of the rarest tiers in competitive speedcubing, a benchmark achieved by only a tiny fraction of the 39,482 active competitors registered with the World Cube Association (WCA) between 2022 and 2024.

To understand what separates world-record holders from the rest of the field, and to identify which rising competitors are on the verge of breaking into the upper ranks, I analyzed millions of official tournament attempts across 13 relational tables from the WCA public database.

---

### The Grind Behind a Sub-5 Second Solve

World-record solves look effortless on video, often lasting barely three seconds. Currently, American speedcuber Max Park holds the official single-solve world record at **3.13 seconds**, set in June 2023, breaking Yusheng Du’s previous record of **3.47 seconds** from November 2018.

But tournament records show that elite speed is built over hundreds of official competition attempts, not overnight breakthroughs.

Looking at the progression of the world’s top 10 ranked single-solve speedcubers, competitors completed an average of **510.5 official tournament solves** before logging their first sub-5 second solve. Even the fastest riser in the top 10 needed nearly 100 official attempts, while others logged nearly 900 competition solves before breaking the barrier.

![Max Park Solve Time Progression](chart1_max_park_trajectory.png)

Max Park’s 12-year tournament trajectory illustrates that steady curve: starting with official solves averaging 15 to 20 seconds in 2012, his times dropped consistently over thousands of attempts into sub-6 second territory, interrupted only by the 2020–2021 global pandemic shutdown before culminating in his 2023 world record.

---

### Five Rising Competitors to Watch

While the top 10 grab the headlines, thousands of competitors are steadily climbing the global rankings just outside the spotlight.

To find "up-and-coming" speedcubers who haven't yet cracked the global elite, I filtered for competitors currently ranked outside the top 10,000 worldwide (`worldRank > 10,000`) who already hold a personal record under 9.5 seconds. To separate consistent risers from one-off lucky solves, I required at least **three official sub-10 second solves** and a net drop in solve times between their first and most recent competitions.

Ranking those candidates by total sub-10 second solves highlights five emerging competitors to watch:

![Top 5 Rising Speedcubers](chart2_up_and_comers.png)  
**[Explore the interactive version of this chart on Datawrapper →](https://datawrapper.dwcdn.net/TdCx4/1/)**

* **Karol Piskorek (`2021PISK01`):** Ranked 10,180th globally with a 9.41-second personal best, Piskorek leads the group with **12 official sub-10 second solves**, showing the strongest consistency near the top-10,000 threshold.
* **Bohdan Hromchak (`2012HROM01`):** Sitting right on the doorstep of the top 10,000 at rank 10,016 with a 9.38-second personal best and **10 official sub-10 solves**, cutting 3.70 seconds off his initial competition pace.
* **Michael Fairbairn (`2016FAIR01`):** Ranked 10,274th with a 9.43-second personal best and **10 official sub-10 solves**, shaving 2.43 seconds off his early tournament rounds.
* **Tom Noble (`2019NOBL01`):** Ranked 10,388th with a 9.45-second personal best and **9 official sub-10 solves**, posting the steepest overall improvement in the group with an 8.20-second drop since his debut.
* **Satvik Sharma (`2022SHAR39`):** Ranked 10,441st with a 9.46-second personal best and **9 official sub-10 solves**, cutting 5.14 seconds from his initial tournament rounds.

---

### Methodology & Limitations

* **Data Source:** Public World Cube Association (WCA) database export (`Results_333`, `RanksSingle_333`, `Competitions`, `Persons`, and `RoundTypes`), covering official 3x3x3 tournament solves through 2024.
* **Definitions & Filtering:** "Active" speedcubers were defined as competitors who participated in at least two official WCA competitions between 2022 and 2024 (accounting for multi-round events). Uncompleted attempts (`0`) and DNF/DNS penalties (`< 0`) were excluded prior to calculating solve trajectories.
* **Limitations:** WCA records capture only official tournament solves, not the tens of thousands of at-home practice solves competitors complete between events. Additionally, the 2020–2021 competition gap reflects pandemic event cancellations rather than competitor inactivity.
* **Source Code:** [View the full R script (`wca_speedcubing_analysis.R`)](wca_speedcubing_analysis.R)
