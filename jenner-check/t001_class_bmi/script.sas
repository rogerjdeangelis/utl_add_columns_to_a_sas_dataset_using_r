/* Adapted from utl_add_columns_to_a_sas_dataset_using_r.sas
   (rogerjdeangelis/utl_add_columns_to_a_sas_dataset_using_r)

   The original script hands sashelp.class off to R (via a Dulles JDBC
   bridge, %utl_submit_r64, and either dplyr::mutate or sqldf) so R can
   add a computed BMI column and write the result back into a SAS
   library. That R round trip can't run inside Jenner, so this bundle
   keeps the SAS side exactly as authored and performs the same column
   add natively in SAS, using the author's own formula and options:

       703 * WEIGHT / (HEIGHT * HEIGHT) as BMI

   which is the literal sqldf() query from the source script, just
   run through PROC SQL instead of round-tripping through R.
*/

options validvarname=upcase;

libname temp "./temp";

data temp.class;
  set sashelp.class(obs=5);
run;quit;

/* in case you rerun */
%macro utlfkil(fname);
  %local urc;
  %let urc = %sysfunc(filename(fref,&fname));
  %if %sysfunc(fexist(fref)) %then %do;
    %let urc = %sysfunc(fdelete(fref));
  %end;
  %let urc = %sysfunc(filename(fref));
%mend;
%utlfkil(./temp/classbmi.sas7bdat);

/* SAS-native equivalent of the source script's sqldf() BMI add */
proc sql;
  create table temp.classBmi as
  select
      *
     ,703 * WEIGHT / (HEIGHT * HEIGHT) as BMI
  from
      temp.class
  ;
quit;

proc print data=temp.classBmi;
title "BMI added";
run;quit;
