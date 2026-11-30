libname Project ".";

proc sort data=Project.demog_bs805_f22;
	by demogid;
run;
proc sort data=Project.labs_bs805_f22;
	by labsid;
run;
proc sort data=Project.neuro_bs805_f22;
	by neuroid;
run;

data project_temp;
	merge Project.demog_bs805_f22 Project.labs_bs805_f22 Project.neuro_bs805_f22;
run;

proc format;
	value malef 	0="Female" 
					1="Male";
	value educgf 	1="Education <8 years" 
					2="Education >=8 years, no HS degree" 
					3="HS degree, but no college"
					4="At least some college";
	value adin7yrsf	0="No AD in 7 years"
					1="AD in 7 years";
	value hcyge14f	0="HCY<14"
					1="HCY>=14";
	value agegrpf	0="65-74 years old"
					1="75-79 years old"
					2="80-84 years old"
					3="85-89 years old";
	value hsdegf	0="Less than HS degree"
					1="HS degree or higher";
	value excludef	0="non-missing ADin7yrs value"
					1="missing ADin7yrs value";
	value mmseff	0="No cognitive deficits"
					1="Cognitive deficits";
run;

data Project.fulldataset;
	set project_temp;
	
	lhcy=log(hcy);
	
	if 0 < hcy < 14 then hcyge14=0;
	else if hcy >= 14 then hcyge14=1;
	
	if 65 <= age <=74 then agegrp=0;
	else if 75 <= age <=79 then agegrp=1;
	else if 80 <= age <=84 then agegrp=2;
	else if 85 <= age <=89 then agegrp=3;
	
	if educg = 1 or educg = 2 then hsdeg=0; 
	else if educg = 3 or educg = 4 then hsdeg=1;
	
	if adin7yrs = . then exclude = 1;
	else exclude=0;
	
	if educg = 1 and mmse > 22 then mmsef=0;
	else if educg =1 and 0 < mmse <= 22 then mmsef=1;
	
	if educg = 2 and mmse > 24 then mmsef=0;
	else if educg =2 and 0 < mmse <= 24 then mmsef=1;
	
	if educg = 3 and mmse > 25 then mmsef=0;
	else if educg =3 and 0 < mmse <= 25 then mmsef=1;
	
	if educg = 4 and mmse > 26 then mmsef=0;
	else if educg =4 and 0 < mmse <= 26 then mmsef=1;
	
	label demogid="Subject ID in Demographics" age= "Age (years)" male="Sex" educg="Education level"
	pkyrs="Pack years of cigarette smoking" labsid="Subject ID in Labs" 
	hcy="Plasma homocysteine level (μmol/L)" folate="Plasma folate (nmol/L)"
	vitb12="Plasma vitamin B12 (pmol/L)" vitB6="Plasma B6 (nmol/L)" neuroid="Subject ID in Neuro"
	mmse="Mini-Mental State Examination Score (0-30)" adin7yrs="AD in 7 years f/u"
	lhcy="Natural log of HCY" agegrp="Age group" hsdeg="HS degree or higher vs. no HS degree" 
	exclude="Missing adin7yrs" mmsef="Presence of cognitive deficits based on education and mmse" 
	hcyge14="HCY >= 14 vs. HCY < 14";
	
	format male malef. educg educgf. adin7yrs adin7yrsf. hcyge14 hcyge14f. agegrp agegrpf.
	hsdeg hsdegf. exclude excludef. mmsef mmseff.;
run;

proc contents data=project.fulldataset; run;

data temp;
	set project.fulldataset;
	where exclude=0;
	drop exclude;
run;

proc glm data=temp;
	class agegrp;
	model lhcy=agegrp;
	means agegrp;
	means agegrp / tukey cldiff;
	lsmeans agegrp / stderr adjust=tukey tdiff;
	title "Q7. 1-factor ANOVA of mean log hcy by age group";
run;
/* question 9 */
proc glm data=temp;
	class male;
	model mmse=lhcy male lhcy*male / solution;
	title "Q9. Multiple linear regression predicting MMSE with interaction";
run;

proc glm data=temp;
	class male;
	model mmse=lhcy male / solution;
	lsmeans male / stderr tdiff;
	title "Q9. Multiple linear regression predicting MMSE without interaction";
run;

/* question 10 */
proc sgplot data=temp;
	scatter x=lhcy y=mmse;
	title "Q10. Scatterplot of log hcy and MMSE score";
