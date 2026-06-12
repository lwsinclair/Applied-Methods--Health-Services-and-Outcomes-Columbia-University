/* tnh2115 HW 2 - Multivariable Logistic Regression: IVH and Neonatal Death
   Source: tnh2115_HW2.sas
   Adaptation: libname A replaced by inline data step with mock VLBW sample
   Variables: dead ivh2 pneumo delivery_new twin inout_new bwt gest */

/* Mock dataset: very low birthweight neonates (hw2_vlbw)
   dead=1 (died), ivh2=1 (intraventricular hemorrhage),
   pneumo=1 (pneumothorax), delivery_new (1=C-Section,2=Vaginal,9=Unknown),
   twin=1 (twin birth), inout_new (1=Born at Duke,2=Transport),
   bwt (birthweight in grams), gest (gestational age in weeks) */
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

proc format;
value deadf 1="dead" 0="Alive";
value ivh2f 1="Yes" 0="No";
value pneumof 1="Yes" 0="No";
value delivery_newf 1="C-Section" 2="Vaginal" 9="Unknown";
value twinf 1="Yes" 0="No";
value inout_newf 1="Born at Duke" 2="Transport";
run;

%let var_format = dead deadf. ivh2 ivh2f. pneumo pneumof.
                  delivery_new delivery_newf. twin twinf. inout_new inout_newf.;
%let baseline = pneumo delivery_new twin inout_new;

/* Evaluate association between baseline factors and exposure / outcome */
proc freq data=hw2_vlbw;
format &var_format.;
table (&baseline.)ivh2 / nopercent nocol chisq;
table (&baseline.)dead / nopercent nocol chisq;
run;

/* 1) Unadjusted OR between IVH and death */
proc logistic data=hw2_vlbw;
class ivh2 (ref='0') / param=ref;
model dead (event='1') = ivh2;
run;

/* 2) Univariate screens for model building */
proc logistic data=hw2_vlbw;
model dead (event='1') = ivh2;
run;

proc logistic data=hw2_vlbw;
model dead (event='1') = pneumo;
run;

proc logistic data=hw2_vlbw;
model dead (event='1') = bwt;
run;

proc logistic data=hw2_vlbw;
model dead (event='1') = gest;
run;

/* 3) Full candidate model */
proc logistic data=hw2_vlbw;
class ivh2 (ref='0') / param=ref;
class pneumo (ref='0') inout_new (ref='1');
model dead (event='1') = ivh2 pneumo inout_new bwt gest;
run;

/* 4) Reduced model (drop inout_new: non-significant and not a confounder) */
proc logistic data=hw2_vlbw;
class ivh2 (ref='0') / param=ref;
class pneumo (ref='0');
model dead (event='1') = ivh2 pneumo bwt gest;
run;

/* 5) Add back non-candidates */
proc logistic data=hw2_vlbw;
class ivh2 (ref='0') / param=ref;
class pneumo (ref='0') delivery_new (ref='1') twin (ref='0');
model dead (event='1') = ivh2 pneumo bwt gest delivery_new twin;
run;

/* Final parsimonious model */
proc logistic data=hw2_vlbw;
class ivh2 (ref='0') / param=ref;
class pneumo (ref='0');
model dead (event='1') = ivh2 pneumo bwt gest;
run;
