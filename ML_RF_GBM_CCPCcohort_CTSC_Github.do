***StataNow 19.5
***August 2026
***author Larisa Tereshchenko, MDPhD
***tereshl@ccf.org 


tab incl
stdescribe
stset ttdeathy, id(id) failure(CVDdeath==1) scale(1)
stdescribe
stdescribe if incl==1
stptime
stptime, per(1000)
sum _t
sum _t if incl==1
sum _t if incl==0
tab CVDdeath
tab CVDdeath if incl==1
tab death if incl==1
tab death if incl==1 & death > 1
tab death if incl==1 & death > 2
stset ttdeathy, id(id) failure( fCVD_not ==1) scale(1)
stptime if incl==1, per(1000)
stset ttdeathy, id(id) failure( CVDdeath ==1) scale(1)
stptime if incl==1, per(1000)
stset ttdeathy, id(id) failure(dead ==1) scale(1)
stptime if incl==1, per(1000)
stptime if incl==0, per(1000)
tab dead
stptime , per(1000)
stptime if incl==1, per(1000) at(10)
stptime if incl==0, per(1000) at(10)




keep if incl==0
drop QRSON - CardiologyVisitCount educ q5PTF q5DTNPV1 QRS120 QTc_440_460 HR80 mrn PatientID code1 - conc1 conc2 conc3 conc4 conc5 conc6 conc7 conc8 conc9 conc10 conc11 conc12 conc13 conc14 conc15 conc16 conc17 conc18 conc19 conc20 conc21 conc22 conc23 conc24 conc25 conc26 conc27 conc28 conc29 conc30 random incl _st _d _t _t0


keep if incl==1
drop QRSON - CardiologyVisitCount educ q5PTF q5DTNPV1 QRS120 QTc_440_460 HR80 mrn PatientID code1 - conc1 conc2 conc3 conc4 conc5 conc6 conc7 conc8 conc9 conc10 conc11 conc12 conc13 conc14 conc15 conc16 conc17 conc18 conc19 conc20 conc21 conc22 conc23 conc24 conc25 conc26 conc27 conc28 conc29 conc30 random incl _st _d _t _t0
sum

drop heart_aneurism SCA congenital_heart - chf vsd leftHF rhd CHD- vhd AAD3 AAD1 digoxin
tab CVDdeath, mis
list fCVD_definite - fCVD_not in 2049

sum ttdeathy if dead==0 & incl==1 & ttdeathy < 10
gen cens10 = 1 if dead==0 & ttdeathy < 10
recode cens10 (.=0)

h2o init
_h2oframe put, into(PCcohort_cvd) current
_h2oframe describe

_h2oframe toenum dead DTNPV1 white heart_murmur HTN lipid chest_pain fatigue dizziness dm dyspnea palpitations obesity heart_aneurism SCA congenital_heart cvd hf chf vsd LBBB leftHF rhd CHD cor_pulm pericard AF vhd healthy limb_pain labs_abn abnECG BB ACEI ARB statin AAD3 AAD1 digoxin CCB_nond CCB_dih aldosteroneA alphaB cardVis_ab1 AVB-cens10 , replace
_h2oframe describe
_h2oframe put, into(CVDfreePCcohort) current
_h2oframe describe
_h2oframe toenum dead white DTNPV1 heart_murmur-alphaB cardVis_ab1-LBBB_ecg, replace
_h2oframe describe
_h2oframe dir
_h2oframe split CVDfreePCcohort , into(training testing) split(0.8 0.2) rseed(9999999)
_h2oframe change training

***ECG-only model
h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB, h2orseed(19) cv(10, stratify) balanceclasses
h2omlest store gb_ecg_cvd
h2omlgraph scorehistory, bsline table
h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB, h2orseed(9999999) cv(10, stratify) balanceclasses ntrees(10(10)300) maxdepth(3(3)18) tune(metric(logloss) grid(random))

***model 1 ecg-only
**h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB LBBB_ecg, h2orseed(19) cv(10, stratify) balanceclasses
**new best model
h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB LBBB_ecg, h2orseed(9999999) cv(10, stratify) balanceclasses samprate(0.2)
h2omlest store gb_ecg_cvd
h2omlgraph scorehistory, bsline
help h2omlgraph scorehistory
h2omlgraph scorehistory, bsline table

h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB, h2orseed(9999999) cv(3, stratify) balanceclasses ntrees(300) maxdepth(10)
h2omlest store gb_ecg_cvd_300_10
h2omlgraph scorehistory, bsline table

***best ECG-only model
h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB, h2orseed(9999999) cv(3, stratify) balanceclasses predsamprate(0.15)
h2omlest store gb_ecg_cvd_rate15
h2omlgraph scorehistory, bsline table

h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB, h2orseed(9999999) cv(3, stratify) balanceclasses ntrees(100) maxdepth(6)
h2omlest store gb_ecg_cvd_100trees_depth6
h2omlgraph scorehistory, bsline table

h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB, h2orseed(9999999) cv(10, stratify) balanceclasses ntrees(3) maxdepth(10)
h2omlest store gb_ecg_cvd_3trees_depth10
h2omlgraph scorehistory, bsline table

h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB, h2orseed(9999999) cv(3, stratify) balanceclasses ntrees(200) maxdepth(8)
h2omlest store gb_ecg_cvd_200trees_depth8
h2omlgraph scorehistory, bsline table

h2omlgof *
h2omlgof *, frame(testing)
h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB, h2orseed(9999999) cv(3, stratify) balanceclasses lrate(0.9)
h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB, h2orseed(9999999) cv(3, stratify) balanceclasses predsamprate(0.1)
h2omlest store gb_ecg_rate10
h2omlgraph scorehistory, bsline table
h2omlgof *
h2omlgof *, frame(testing)
h2omlest dir

h2omlest restore gb_ecg_cvd_rate15
h2omlestat threshmetric
h2omlestat confmatrix
h2omlestat confmatrix, metric(precision)
h2omlestat confmatrix, metric(accuracy)
h2omlestat confmatrix, metric(recall)
h2omlestat confmatrix, metric(specificity)
h2omlestat confmatrix, metric(f2)
h2omlpredict gbecg_hat
h2omlpredict gbecg_class, class
h2omlpredict pr1_gbecg pr2_gbecg, pr
h2omlgraph varimp, top(20)
h2omlgraph shapsummary, top(20) startcolor(red)
h2omlgraph shapsummary, top(20)
list fCVD_definite CVDdeath in 8496
h2omlgraph shapvalues, obs(8496) top(20)
h2omlgraph shapvalues, obs(100) top(20)
h2omlgraph shapvalues, obs(7000) top(20)
h2omlgraph shapvalues, obs(6000) top(20)
h2omlgraph shapvalues, obs(6100) top(20)
h2omlgraph shapvalues, obs(6200) top(20)
h2omlgraph shapvalues, obs(6300) top(20)
h2omlgraph roc
h2omlgraph rocpr
h2omlgraph prcurve
 
 ***model 2
_h2oframe change training
h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB white sex age HTN dm obesity , h2orseed(19) cv(10, stratify) balanceclasses
h2omlest store gbecgM2
h2omlgraph scorehistory, bsline
h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB white sex age HTN dm obesity, h2orseed(9999999) cv(3, stratify) balanceclasses predsamprate(0.15)
h2omlgraph scorehistory, bsline table
h2omlest store gbecgM2_rate15
h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB white sex age HTN dm obesity, h2orseed(9999999) cv(3, stratify) balanceclasses ntrees(300) maxdepth(16)
h2omlest store gb_ecg_trees300
h2omlgof gb_ecg_trees300 gbecgM2 gbecgM2_rate15
h2omlgof gb_ecg_trees300 gbecgM2 gbecgM2_rate15, frame(testing)
h2omlest restore gbecgM2
h2omlgraph scorehistory, bsline table
h2omlestat threshmetric
h2omlestat confmatrix, metric(precision)
h2omlestat confmatrix, metric(accuracy)
h2omlestat confmatrix, metric(recall)
h2omlestat confmatrix, metric(specificity)
h2omlestat confmatrix, metric(f2)
h2omlestat confmatrix
 h2omlpredict gbecgM2_hat
 h2omlpredict gbecgM2_class, class
 h2omlpredict pr1_gbecgM2 pr2_gbecgM2, pr
 h2omlgraph varimp, top(20)
h2omlgraph shapsummary, top(20)
h2omlgraph shapvalues, obs(6100) top(20)
h2omlgraph shapvalues, obs(6300) top(20)
h2omlgraph shapvalues, obs(6301) top(20)

***Model 3
_h2oframe change training
h2oml gbbinclass CVDdeath hr-PPDEEP_aVF QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB white sex age HTN dm obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations, h2orseed(19) cv(10, stratify) balanceclasses
h2omlgraph scorehistory, bsline table
h2omlest store gbecgM3
h2omlestat threshmetric
h2omlestat confmatrix, metric(precision)
h2omlestat confmatrix, metric(accuracy)
h2omlestat confmatrix, metric(recall)
h2omlestat confmatrix, metric(specificity)
h2omlestat confmatrix, metric(f2)
h2omlestat confmatrix
 h2omlpredict gbecgM3_hat
 h2omlpredict gbecgM3_class, class
 h2omlpredict pr1_gbecgM3 pr2_gbecgM3, pr
 h2omlgraph varimp, top(20)
h2omlgraph shapsummary, top(20)
h2omlgraph shapvalues, obs(6100) top(20)
h2omlgraph shapvalues, obs(6301) top(20)
h2oml gbbinclass CVDdeath  white sex age HTN dm obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations, h2orseed(19) cv(10, stratify) balanceclasses
h2omlgraph scorehistory, bsline table
h2omlest store gbecgMclin
h2omlestat threshmetric
h2omlestat confmatrix, metric(precision)
h2omlestat confmatrix, metric(accuracy)
h2omlestat confmatrix, metric(recall)
h2omlestat confmatrix, metric(specificity)
h2omlestat confmatrix, metric(f2)
h2omlestat confmatrix
 h2omlpredict gbecgMclin_hat
 h2omlpredict gbecgMclin_class, class
 h2omlpredict pr1_gbecgMclin pr2_gbecgMclin, pr
 h2omlgraph varimp, top(20)
h2omlgraph shapsummary, top(20)
h2omlestat threshmetric
h2omlgraph shapvalues, obs(6100) top(20)
h2omlgraph shapvalues, obs(6301) top(20)
h2omlgraph shapvalues, obs(6300) top(20)
h2omlgraph shapvalues, obs(6302) top(20)
h2omlgraph shapvalues, obs(6303) top(20)
h2omlgraph shapvalues, obs(6304) top(20)
h2omlest dir
h2omlgof gb_ecg_cvd_rate15 gbecgMclin gbecgM2 gbecgM3
h2omlgof gb_ecg_cvd_rate15 gbecgMclin gbecgM2 gbecgM3, frame(testing)




***final analysis 5-14-26

h2oml gbbinclass CVDdeath hr-PPDEEP_aVF  QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB  LBBB_ecg, h2orseed(1999) cv(10) predsamprate(0.15)
h2omlgraph scorehistory, table bsline
h2omlest store gbECG

h2omlpredict gbecg_hat
h2omlpredict gbecg_class, class
h2omlpredict pr1_gbecg pr2_gbecg, pr

h2omlestat threshmetric
h2omlestat confmatrix, metric(precision)
h2omlestat confmatrix, metric(accuracy)
h2omlestat confmatrix, metric(recall)
h2omlestat confmatrix, metric(specificity)
h2omlestat confmatrix, metric(f2)
h2omlestat confmatrix



h2omlgraph shapvalues, obs(6801)

h2omlgraph shapvalues, obs(4)


***model 2 ECG+clinical
h2oml gbbinclass CVDdeath hr-PPDEEP_aVF  QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB  LBBB_ecg  white sex age HTN dm obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations , h2orseed(1999) cv(10)
h2omlest store gbECGclin
h2omlgraph scorehistory, table bsline

h2omlpredict gbecgcl_hat
h2omlpredict gbecgcl_class, class
h2omlpredict pr1_gbecgcl pr2_gbecgcl, pr

h2omlestat threshmetric
h2omlestat confmatrix, metric(precision)
h2omlestat confmatrix, metric(accuracy)
h2omlestat confmatrix, metric(recall)
h2omlestat confmatrix, metric(specificity)
h2omlestat confmatrix, metric(f2)
h2omlestat confmatrix


h2omlgraph shapvalues, obs(6801)

h2omlgraph shapvalues, obs(4)



****clinical-only GBM

h2oml gbbinclass CVDdeath  white sex age HTN dm obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations , h2orseed(1999) cv(10)
h2omlest store gbclin
h2omlgraph scorehistory, table bsline

h2omlpredict gbcl_hat
h2omlpredict gbcl_class, class
h2omlpredict pr1_gbcl pr2_gbcl, pr

h2omlestat threshmetric
h2omlestat confmatrix, metric(precision)
h2omlestat confmatrix, metric(accuracy)
h2omlestat confmatrix, metric(recall)
h2omlestat confmatrix, metric(specificity)
h2omlestat confmatrix, metric(f2)
h2omlestat confmatrix


h2omlgraph shapvalues, obs(6801)

h2omlgraph shapvalues, obs(4)


***RF ECG-only
****RF ECG only

h2oml rfbinclass CVDdeath hr-PPDEEP_aVF  QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB  LBBB_ecg, h2orseed(1999) cv(10) ntrees(300)
h2omlest store rfECG
h2omlgraph scorehistory, table bsline


h2omlpredict rfecg_hat
h2omlpredict rfecg_class, class
h2omlpredict pr1_rfecg pr2_rfecg, pr

h2omlestat threshmetric
h2omlestat confmatrix, metric(precision)
h2omlestat confmatrix, metric(accuracy)
h2omlestat confmatrix, metric(recall)
h2omlestat confmatrix, metric(specificity)
h2omlestat confmatrix, metric(f2)
h2omlestat confmatrix


h2omlgraph shapvalues, obs(6801)

h2omlgraph shapvalues, obs(4)

***RF ECG+clinical 
h2oml rfbinclass CVDdeath hr-PPDEEP_aVF  QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB LBBB_ecg white sex age HTN dm obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations, h2orseed(1999) cv(10) ntrees(300)
h2omlest store rfECGcl

h2omlgraph scorehistory, table bsline

h2omlpredict rfecgcl_hat
h2omlpredict rfecgcl_class, class
h2omlpredict pr1_rfecgcl pr2_rfecgcl, pr

h2omlestat threshmetric
h2omlestat confmatrix, metric(precision)
h2omlestat confmatrix, metric(accuracy)
h2omlestat confmatrix, metric(recall)
h2omlestat confmatrix, metric(specificity)
h2omlestat confmatrix, metric(f2)
h2omlestat confmatrix

h2omlgraph shapvalues, obs(6801)

h2omlgraph shapvalues, obs(4)

***RF clinical
h2oml rfbinclass CVDdeath white sex age HTN dm obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations, h2orseed(1999) cv(10) ntrees(300)
h2omlest store rfcl

h2omlgraph scorehistory, table bsline

h2omlpredict rfcl_hat
h2omlpredict rfcl_class, class
h2omlpredict pr1_rfcl pr2_rfcl, pr

h2omlestat threshmetric
h2omlestat confmatrix, metric(precision)
h2omlestat confmatrix, metric(accuracy)
h2omlestat confmatrix, metric(recall)
h2omlestat confmatrix, metric(specificity)
h2omlestat confmatrix, metric(f2)
h2omlestat confmatrix


h2omlgraph shapvalues, obs(6801)

h2omlgraph shapvalues, obs(4)

h2omltree, rule dotsaving("D:RF_clin.dot")

h2omlgof *
h2omlgof *, frame(testing)
h2omlest dir

h2omlgraph roc, models(rfECG gbECG rfECGcl gbECGclin rfcl gbclin)
h2omlgraph roc, models(rfECG rfECGcl rfcl)
h2omlgraph roc, models(gbECG gbECGclin gbclin)

h2omlgraph prcurve, models(rfECG gbECG rfECGcl gbECGclin rfcl gbclin)
h2omlgraph prcurve, models(rfECG rfECGcl rfcl)
h2omlgraph prcurve, models(gbECG gbECGclin gbclin)

_h2oframe list FileName CVDdeath in 4
_h2oframe list FileName age sex CVDdeath in 6801
_h2oframe list FileName age sex CVDdeath fCVD_definite fCVD_probable fCVD_possible in 4

***get data back in stata
_h2oframe change testing
**repeat predictions, then

_h2oframe change PCcohort_cvd
_h2oframe generate CVDdeath = dead
h2omlest restore gbclin
h2omlpredict gbcl_hat
h2omlpredict gbcl_class, class
h2omlpredict pr1_gbcl pr2_gbcl, pr
h2omlest restore gbECGclin
h2omlpredict gbecgcl_hat
h2omlpredict gbecgcl_class, class
h2omlpredict pr1_gbecgcl pr2_gbecgcl, pr
h2omlest restore gbECG
h2omlpredict gbecg_hat
h2omlpredict gbecg_class, class
h2omlpredict pr1_gbecg pr2_gbecg, pr
h2omlest restore rfECG
h2omlpredict rfecg_hat
h2omlpredict rfecg_class, class
h2omlpredict pr1_rfecg pr2_rfecg, pr
h2omlest restore rfECGcl
h2omlpredict rfecgcl_hat
h2omlpredict rfecgcl_class, class
h2omlpredict pr1_rfecgcl pr2_rfecgcl, pr
h2omlest restore rfcl
h2omlpredict rfcl_hat
h2omlpredict rfcl_class, class
h2omlpredict pr1_rfcl pr2_rfcl, pr

***Calibration
****calibration slope and intercept

gen logit_gbecg = log(pr2_gbecg/(1-pr2_gbecg))
gen logit_gbecgcl = log(pr2_gbecgcl/(1-pr2_gbecgcl))
gen logit_gbcl = log(pr2_gbcl/(1-pr2_gbcl))
gen logit_rfecg = log( pr2_rfecg /(1-pr2_rfecg ))
gen logit_rfecgcl = log( pr2_rfecgcl /(1-pr2_rfecgcl ))
gen logit_rfcl = log( pr2_rfcl /(1-pr2_rfcl ))

logit CVDdeath logit_rfecg if dataset==1
logit CVDdeath logit_rfecg if dataset==2
logit dead logit_rfecg if dataset==3

***O/ECGsumm CVDdeath
summ CVDdeath
local observed = r(sum)
summ pr2_gbecg 
local expected = r(sum)
display `observed' / `expected'

**# Bookmark #4
calibrationbelt CVDdeath pr2_gbecgcl , devel("external") cLevel1(0.99) cLevel2(0.95) maxDeg(1)
calibrationbelt CVDdeath pr2_gbcl , devel("external") cLevel1(0.99) cLevel2(0.95) maxDeg(1)
calibrationbelt CVDdeath pr2_gbecg , devel("external") cLevel1(0.99) cLevel2(0.95) maxDeg(1)
calibrationbelt CVDdeath pr2_rfecg , devel("external") cLevel1(0.99) cLevel2(0.95) maxDeg(1)
calibrationbelt CVDdeath pr2_rfecgcl , devel("external") cLevel1(0.99) cLevel2(0.95) maxDeg(1)
calibrationbelt CVDdeath pr2_rfcl , devel("external") cLevel1(0.99) cLevel2(0.95) maxDeg(1)

graph combine RFecg.gph RFcl.gph RFecgcl.gph GBecg.gph GBcl.gph GBecgcl.gph, xcomm ycommon r(2) col(3) imargin(0 0 0 0) iscale(0.5)

h2omlgraph prcurve, models(rfECG gbECG rfECGcl gbECGclin rfcl gbclin) frame(testing)
h2omlgraph roc, models(rfECG gbECG rfECGcl gbECGclin rfcl gbclin) frame(testing)

*****calculate ASCVD PCE - see separate do file
gen htnmeds = 1 if BB ==1 |ACEI==1 | ARB==1 | CCB_nond==1 | CCB_dih==1 | aldosteroneA==1 | alphaB==1

***calculate PREVENT equation

ssc install prevent
help prevent
prevent10 , female(female) age(age) chol(tc) hdl(hdl) sbp(sbp) diab(diabetes) smoke(smoke) bmi(BMI) gfr(eGFR) antihtn(bpmed) statin(statin)
 prevent10 , female(female) age(age) chol(tc) hdl(hdl) sbp(sbp) diab(diabetes) smoke(smoke) bmi(BMI) gfr(eGFR) antihtn(bpmed) statin(statin) include
 
roccomp CVDdeath ascvd10 pce10_pct pr2_gbecgcl  if dataset==2
 
 
****lasso and elastic net ECG-only
stset ttdeathy, failure(CVDdeath==1) scale(1)

lasso cox hr-PPDEEP_aVF  QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB  LBBB_ecg if dataset==1, selection(bic) rseed(9693)
estimates store cv_bic
predict y_cv
lassoinfo
lassoknots
lassocoef cv_bic, display(coef)
calibrationbelt CVDdeath y_cv, devel("external")
lasso cox hr-PPDEEP_aVF  QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB  LBBB_ecg if dataset==1, selection(adaptive) rseed(9693)
estimates store adaptive
predict y_adaptive
lassoknots
lassocoef adaptive, display(coef)
cvplot
elasticnet cox hr-PPDEEP_aVF  QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB  LBBB_ecg if dataset==1, selection(bic) rseed(9693)
estimates store enet
predict y_enet
lassoinfo
lassoknots
lassocoef enet, display(coef)
lassogof cv_bic adaptive enet if dataset ==2
lassogof cv_bic adaptive enet if dataset ==2, postselection
roctab CVDdeath y_enet if dataset==2, summary
roctab CVDdeath y_cv if dataset==2, summary
roctab CVDdeath y_adaptive if dataset==2, summary

****lasso and elastic net clinical-only
lasso cox  white sex age HTN diabetes obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations if dataset==1, selection(bic) rseed(9693)
estimates store cv_bic_clin
predict y_cv_clin
lassoinfo
lassoknots
lassocoef cv_bic_clin, display(coef)
calibrationbelt CVDdeath y_cv_clin, devel("external")
lasso cox white sex age HTN diabetes obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations if dataset==1, selection(adaptive) rseed(9693)
estimates store adaptive_clin
predict y_adaptive_clin
lassoknots
lassocoef adaptive_clin, display(coef)
cvplot
elasticnet cox white sex age HTN diabetes obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations if dataset==1, selection(bic) rseed(9693)
estimates store enet_clin
predict y_enet_clin
lassoinfo
lassoknots
lassocoef enet_clin, display(coef)
lassogof cv_bic_clin adaptive_clin enet_clin if dataset ==2
roctab CVDdeath y_enet_clin if dataset==2, summary
roctab CVDdeath y_cv_clin if dataset==2, summary
roctab CVDdeath y_adaptive_clin if dataset==2, summary

****lasso and elastic net clinical&ECG
lasso cox hr-PPDEEP_aVF  QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB LBBB_ecg  white sex age HTN diabetes obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations if dataset==1, selection(bic) rseed(9693)
estimates store cv_bic_clinECG
predict y_cv_clinECG
lassoinfo
lassoknots
lassocoef cv_bic_clinECG, display(coef)
calibrationbelt CVDdeath y_cv_clinECG, devel("external")

lasso cox hr-PPDEEP_aVF  QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB LBBB_ecg  white sex age HTN diabetes obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations if dataset==1, selection(adaptive) rseed(9693)
estimates store adaptive_clinECG
predict y_adaptive_clinECG
lassoknots
lassocoef adaptive_clinECG, display(coef)
cvplot

elasticnet cox hr-PPDEEP_aVF  QT QTc DTNPpV1 PTF DTNPV1 AVB-LVH LBBB LBBB_ecg  white sex age HTN diabetes obesity heart_murmur lipid chest_pain fatigue dizziness dyspnea palpitations if dataset==1, selection(bic) rseed(9693)
estimates store enet_clinECG
predict y_enet_clinECG
lassoinfo
lassoknots
lassocoef enet_clinECG, display(coef)

lassogof cv_bic_clinECG adaptive_clinECG enet_clinECG if dataset ==2
roctab CVDdeath y_enet_clinECG if dataset==2, summary
roctab CVDdeath y_cv_clinECG if dataset==2, summary
roctab CVDdeath y_adaptive_clinECG if dataset==2, summary





