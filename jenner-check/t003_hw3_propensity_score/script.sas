/* tnh2115 HW 3 - Propensity Score Methods for IVH and Neonatal Death
   Source: tnh2115_HW3-2.sas
   Adaptation: libname A replaced by inline data; external macros (%GREEDMTCH,
   %stddiff) omitted; PROC SURVEYLOGISTIC (IPTW) and PS stratification retained */

/* Mock dataset: VLBW neonates with birthweight and gestational age categories */
data hw2_vlbw;
input dead ivh2 pneumo delivery_new twin inout_new bwt gest;
datalines;
0 0 0 2 0 1 1250 30
0 0 0 1 0 1 1100 29
0 0 0 2 1 1 980  28
0 0 1 1 0 1 1050 29
0 1 0 2 0 1 890  27
0 1 1 1 0 2 750  26
0 0 0 2 0 1 1350 31
0 0 0 1 1 1 1200 30
0 1 0 2 0 1 820  27
0 0 0 2 0 1 1450 32
1 1 1 1 0 2 620  24
1 1 0 2 0 2 680  25
1 1 1 1 0 1 590  23
1 0 0 1 0 2 500  22
1 1 1 2 0 2 550  23
0 0 0 1 0 1 1320 31
0 1 0 2 0 1 870  27
0 0 0 2 1 1 1180 30
0 0 1 1 0 2 780  26
0 1 1 2 0 1 700  25
0 0 0 1 0 1 1400 32
0 0 0 2 0 1 1150 29
0 0 0 1 1 1 1050 28
0 1 0 2 0 1 800  26
1 1 1 1 0 2 640  24
1 1 0 2 0 2 710  25
0 0 0 2 0 1 1280 30
0 0 0 1 0 1 1100 29
0 0 1 2 0 2 860  27
1 1 1 1 0 1 580  23
;
run;

/* Derive birthweight and gestational age categories */
data hw2_vlbw_2;
set hw2_vlbw;
if bwt <= 880 then bwt_cat = 1;
else if 880 < bwt <= 1100 then bwt_cat = 2;
else if 1100 < bwt <= 1290 then bwt_cat = 3;
else if 1290 < bwt <= 1580 then bwt_cat = 4;

if gest <= 27 then gest_cat = 1;
else if 27 < gest <= 29 then gest_cat = 2;
else if 29 < gest <= 31 then gest_cat = 3;
else if 31 < gest <= 38 then gest_cat = 4;
run;

%let baseline = pneumo delivery_new twin inout_new gest_cat bwt_cat;

/* PS Step 1: Logistic regression model for propensity score (no interaction) */
proc logistic data=hw2_vlbw_2 plots(only)=roc;
class pneumo (ref='0') inout_new (ref='1') twin (ref='0')
      delivery_new (ref='1') bwt_cat (ref='1') gest_cat (ref='1') / param=ref;
model ivh2 (event='1') = pneumo inout_new bwt_cat gest_cat twin delivery_new / lackfit;
output out=ps_no_interaction predicted=propensity_score;
run;

/* Check propensity scores by IVH status */
proc print data=ps_no_interaction (obs=5);
where ivh2 = 1;
run;

proc print data=ps_no_interaction (obs=5);
where ivh2 = 0;
run;

/* PS Step 1 main-effects model for comparison */
proc logistic data=hw2_vlbw_2;
class pneumo (ref='0') inout_new (ref='1') / param=ref;
model ivh2 (event='1') = pneumo inout_new bwt_cat gest_cat;
output out=ps_any2b_interaction predicted=propensity_score;
run;

/* PS-IPTW: calculate inverse probability of treatment weights */
data ps_iptw;
set ps_no_interaction;
if ivh2 = 1 then iptw = 1 / propensity_score;
else if ivh2 = 0 then iptw = 1 / (1 - propensity_score);
run;

/* Check IPTW balance by baseline factors */
proc freq data=ps_iptw;
weight iptw;
table (&baseline.) * ivh2 / chisq;
run;

/* PS Step 2 Outcome Model: IPTW weighted logistic */
proc surveylogistic data=ps_iptw;
class ivh2 (ref='0') / param=ref;
model dead (event='1') = ivh2;
weight iptw;
run;

/* PS Stratification */
proc rank data=ps_no_interaction out=ps_no_interaction_stra5 groups=5;
var propensity_score;
ranks ps_pred_rank;
run;

proc means data=ps_no_interaction_stra5;
var propensity_score;
class ps_pred_rank ivh2;
run;

proc freq data=ps_no_interaction_stra5;
table ivh2 * ps_pred_rank / nopercent nocol;
run;

/* PS Stratification: distribution by quintile and outcome */
proc freq data=ps_no_interaction_stra5;
table ps_pred_rank * (dead ivh2) / nopercent nocol;
run;

/* PS Regression covariate adjustment */
proc logistic data=ps_no_interaction;
class ivh2 (ref='0') / param=ref;
model dead (event='1') = ivh2 propensity_score propensity_score*propensity_score;
run;
