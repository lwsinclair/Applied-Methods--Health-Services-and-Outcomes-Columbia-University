/* tnh2115 HW 1 - Beam Radiation and Endometrial Cancer Mortality
   Source: tnh2115_hw1-2.sas
   Adaptation: libname A replaced by inline data step with mock sample rows
   Variables: age_cat2_new race_2_new INSURANCE_STATUS_new income_new
              urban_rural_new cdcc_new Stage_group_cat LND FACILITY_LOCATION_cat
              facility_type Beam grade_new death */

data beam;
input age_cat2_new race_2_new INSURANCE_STATUS_new income_new
      urban_rural_new cdcc_new Stage_group_cat LND
      FACILITY_LOCATION_cat facility_type Beam grade_new death;
datalines;
1 1 2 3 0 0 1 0 1 1 0 1 0
1 1 2 3 0 0 1 0 1 1 0 2 0
2 2 3 2 0 1 2 1 2 1 0 2 0
2 1 3 3 0 0 2 0 1 1 0 1 0
2 3 1 2 1 0 1 1 3 0 0 2 0
3 1 3 4 0 0 2 0 2 1 0 2 0
3 2 2 3 0 1 3 1 3 1 1 3 0
3 1 3 3 0 0 2 1 1 1 1 2 0
3 1 3 3 0 0 3 0 2 1 1 2 0
3 2 3 2 0 2 2 0 4 0 0 3 0
4 1 3 3 0 0 2 0 1 1 0 2 0
4 1 3 4 0 0 1 0 2 1 0 1 0
4 2 3 2 1 1 3 1 3 1 1 3 1
4 1 3 2 0 1 3 0 1 0 1 3 1
4 3 2 1 0 2 4 0 2 0 1 3 1
4 1 3 3 0 1 3 1 2 1 1 3 0
4 2 3 2 0 1 4 0 3 0 1 3 1
5 1 3 2 0 2 3 0 1 1 1 3 1
5 2 3 1 0 2 4 0 2 0 1 3 1
5 1 3 2 0 2 4 0 1 0 1 3 1
1 1 1 3 0 0 1 0 1 1 0 1 0
1 4 0 9 2 0 1 0 4 0 0 2 0
2 1 3 3 0 0 2 0 1 1 0 1 0
2 2 3 3 0 0 2 1 2 1 0 2 0
3 1 3 3 0 0 2 0 3 1 0 2 0
3 1 3 4 0 0 2 0 2 1 0 1 0
3 3 2 2 1 0 1 0 3 0 0 2 0
4 1 3 3 0 0 3 0 1 1 0 3 0
4 2 3 2 0 1 3 1 2 1 1 3 0
5 1 3 1 0 2 4 0 1 0 1 3 1
;
run;

proc format;
value age_cat2_new 1='<50' 2='50-59' 3='60-69' 4='70-79' 5='>/=80';
value race_2_new 1='Non-Spanish: White' 2='Non-Spanish: Black'
                 3='Hispanic' 4='Non-Spanish:Other' 5='Unknown';
value INSURANCE_STATUS_new 0='Not Insured' 1='Private Insurance'
                            2='Medicaid' 3='Medicare' 9='Other/Unknown';
value income_new 1='< $30,000' 2='$30,000 - $35,999'
                 3='$36,000 - $45,999' 4='$46,000 +' 9='Not Available';
value urban_rural_new 0='Metropolitan' 1='Urban' 2='Rural' 9='Unknown';
value cdcc_new 0='0' 1='1' 2='>=2' 9='Unknown';
value Stage_group_cat 1='I' 2='IA' 3='IB' 4='II';
value LND 0='No' 1='Yes';
value FACILITY_LOCATION_cat 1='Eastern' 2='South' 3='Midwest' 4='West';
value facility_type 1='Academic/Research Program' 0='Non-Academic program';
value Beam 1='Yes' 0='No';
value grade_new 1='Well' 2='Moderate' 3='Poorly' 9='Unknown';
value death 0="Alive" 1="Dead";
run;

/* One-way frequency table */
proc freq data=beam;
table age_cat2_new race_2_new INSURANCE_STATUS_new income_new cdcc_new
       urban_rural_new Stage_group_cat FACILITY_LOCATION_cat
       facility_type grade_new LND Beam death;
format age_cat2_new age_cat2_new. race_2_new race_2_new.
       INSURANCE_STATUS_new INSURANCE_STATUS_new. income_new income_new.
       cdcc_new cdcc_new. urban_rural_new urban_rural_new.
       Stage_group_cat Stage_group_cat. LND LND.
       FACILITY_LOCATION_cat FACILITY_LOCATION_cat.
       facility_type facility_type. Beam Beam. grade_new grade_new.
       death death.;
run;

/* Two-way frequency: beam by death */
proc freq data=beam;
table beam*death;
format beam Beam. death death.;
run;

/* Risk ratio and OR for beam -> death */
proc freq data=beam;
    tables beam*death / relrisk;
    format beam Beam. death death.;
run;

/* Logistic: odds ratio beam -> death */
proc logistic data=beam;
    class beam (ref='0') / param=ref;
    model death (event='1') = beam;
run;

/* Confounding assessment: stage and facility type vs. death */
proc freq data=beam;
table (Stage_group_cat facility_type)*death/chisq;
format Stage_group_cat Stage_group_cat. facility_type facility_type. death death.;
run;
