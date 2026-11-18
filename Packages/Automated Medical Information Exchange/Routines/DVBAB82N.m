DVBAB82N ;ALB/CRA/JD - CAPRI DVBAB REPORTS ;07/24/2026
 ;;2.7;AMIE;**258**;APR 10, 1995;Build 27
 ;Per VHA Directive 2004-038, this routine should not be modified
 ;Reference to PRNT^SROESPR in ICR #1203
 ;Reference to File 133 ^SRO(133) in ICR #2237
 ;ALB/CRA new routine to offload tags from DVBAB82
 ;RPT's moved from DVBAB82 - #4(VBACRPON,CRPON),#6,#7,#17
 ;Reference to FMTE^XLFDT in ICR #10103
 ;Reference to UP^XLFSTR in ICR #10104
 ;Reference to GETS^DIQ in ICR #10004
 ;Reference to ^%DTC in ICR #10000
 ;Reference to ^%DT in ICR #10003
 ;Reference to FIND1^DIC in ICR #10006
 Q
 ;
CRPON(DVBSSNA) ; Report # - 4 Reprint C&P Final Report
 ;Added the DVBSSNA parameter for CAPRI-28634.  JD-7/30/26
 ;Parameters
 ;=============
 ; RTYPE : Select Reprint Option (D)ate or (V)eteran
 ; RUNDATE : ORIGINAL PROCESSING date
 ; ANS : Reprinted by the RO or MAS
 ; % : LAB 1 OR 0
 ; DA(1) : Patient IEN for lab results
 ; DFN  : Patient Identification Number
 ;
 ;Next line added for CAPRI-28634.  JD-8/5/26
 S DVBSSNA=$G(DVBSSNA)
 U IO
 N ONE,DVBAQ,DVBAWHO
 S DVBAWHO=$P($G(PARM),U,8),DVBAQ=""
 S RTYPE=$P(PARM,"^",1),RUNDATE=$P(PARM,"^",2),ANS=$P(PARM,"^",3),%=$P(PARM,"^",4),DA(1)=$P(PARM,"^",5),DFN=$P(PARM,"^",6),DA=DA(1)
 I RTYPE="V" D VAL^DVBAB82 Q:DVBERR
 S XDD=^DD("DD"),$P(ULINE,"_",70)="_",ONE="N",Y=DT
 X XDD S HD="Reprint C & P Exams",SUPER=0
 I $D(^XUSEC("DVBA C SUPERVISOR",DUZ)) S SUPER=1
 S DVBCDT(0)=Y,PGHD="Compensation and Pension Exam Report",LOC=DUZ(2),PG=0,DVBCSITE=$S($D(^DVB(396.1,1,0)):$P(^(0),U,1),1:"Not specified")
 I "^D^V^"'[RTYPE S DVBERR=1,^TMP("DVBA",$J,1)="0^Incorrect Data Type" Q
 I ANS="R" K AUTO
 I ANS="M" S AUTO=1
 I "^M^R^"'[ANS S DVBERR=1,^TMP("DVBA",$J,1)="0^Incorrect Data Type" Q
 I RTYPE="D" D GO^DVBCRPRT(DVBSSNA) Q  ;Added DVBSSNA for CAPRI-28634.  JD-8/3/26
 ;DVBA*196 - I6184115FY16 FIX VALIDATION LOGIC FOR "BY VETERAN" TO MEET REQUIREMENTS IN PATCH 192
 I RTYPE="V" D
 . ;AJF;Request Status conversion
 . S RQST=$$RSTAT^DVBCUTL8($P(^DVB(396.3,DA,0),U,18))
 . S ONE="Y",RO=$P(^DVB(396.3,DA,0),U,3)
 . I DVBAWHO=0  D
 .. I RO'=DUZ(2)&('$D(AUTO))&(SUPER=0) W !!,*7,"Those results do not belong to your office.",!! S DVBAQ=1 Q
 .. ;AJF;Request Status conversion
 .. I RO=DUZ(2)&('$D(AUTO))&("RC"'[RQST) W *7,!!,"This request has not been released to the Regional Office yet.",!! S DVBAQ=1 Q
 .. S PRTDATE=$P(^DVB(396.3,DA,0),U,16) I PRTDATE="" W *7,!!,"This has never been printed.",!! I SUPER=0 S OUT=1 S DVBAQ=1 Q
 . I DVBAWHO=1 D
 ..;AJF;Request Status conversion
 .. I "RC"'[RQST W *7,!!,"This request has not been released to the Regional Office yet.",!! S DVBAQ=1 Q
 . I DVBAQ=1 Q
 . I %=1 D REN2^DVBCLABR Q
 . ;D OV^DVBCRPON
 . K DVBAON2 D SETLAB^DVBCPRNT,VARS^DVBCUTIL  D
 ..I DVBAWHO=1 D VBASTEP2^DVBCRPRT
 ..I DVBAWHO=0 D STEP2^DVBCRPRT
 Q
 ;
VBACRPON ; Report#4 - Reprint C&P Final Report by VBA personnel
 ;Parameters
 ;=============
 ; RTYPE : Select Reprint Option (D)ate or (V)eteran
 ; RUNDATE : ORIGINAL PROCESSING date
 ; ANS : Reprinted by the RO or MAS
 ; % : LAB 1 OR 0
 ; DA(1) : Patient IEN for lab results
 ; DFN  : Patient Identification Number
 ;
 S DVBERR=0
 I $D(^TMP("DVBA",$J)) S DVBAX=(^TMP("DVBA",$J))
 U IO
 N ONE
 S RTYPE=$P(PARM,"^",1),RUNDATE=$P(PARM,"^",2),ANS=$P(PARM,"^",3),%=$P(PARM,"^",4),DA(1)=$P(PARM,"^",5),DFN=$P(PARM,"^",6),DA=DA(1)
 I RTYPE="V" D VAL^DVBAB82 Q:DVBERR
 S XDD=^DD("DD"),$P(ULINE,"_",70)="_",ONE="N",Y=DT
 X XDD S HD="Reprint C & P Exams"
 S DVBCDT(0)=Y,PGHD="Compensation and Pension Exam Report",LOC=DUZ(2),PG=0,DVBCSITE=$S($D(^DVB(396.1,1,0)):$P(^(0),U,1),1:"Not specified")
 I "^D^V^"'[RTYPE S DVBERR=1,^TMP("DVBA",$J,1)="0^Incorrect Data Type" Q
 I ANS="R" K AUTO
 I ANS="M" S AUTO=1
 I "^M^R^"'[ANS S DVBERR=1,^TMP("DVBA",$J,1)="0^Incorrect Data Type" Q
 I RTYPE="D" D VBAGO^DVBCRPRT Q
 I RTYPE="V" D
 . S ONE="Y",RO=$P(^DVB(396.3,DA,0),U,3)
 . S PRTDATE=$P(^DVB(396.3,DA,0),U,16)
 . I %=1 D REN2^DVBCLABR Q
 . K DVBAON2 D SETLAB^DVBCPRNT,VARS^DVBCUTIL,VBASTEP2^DVBCRPRT
 Q
 ;
DSRP ; Report # 6 - Reprint a Notice of Discharge Report
 ; Parameters
 ; % : 1=Report on all veterans for a given day (BDATE required)
 ;   : 0=Report on a single Veteran (DFN required)
 ; BDATE : Original Processing Date - $H/FileMan
 ; DFN  : Patient Identification Number
 ;
 N %,BDATE,DFN,DFNIEN
 S DVBSSNR=+$G(DVBSSNR)
 S %=$P(PARM,"^",1),BDATE=$P(PARM,"^",2),DFN=$P(PARM,"^",3),DFNIEN=""
 I %=0,BDATE="" S DVBERR=1,^TMP("DVBA",$J,1)="0^Incorrect Date"  Q
 D DUZ2^DVBAUTIL
 U IO
 I %=1 D VAL^DVBAB82 Q:DVBERR
 I %=1 D  Q
 . S HD="SINGLE NOTICE OF DISCHARGE REPRINTING"
 . D NOPARM^DVBAUTL2
 . I $D(DVBAQUIT) D KILL^DVBAUTIL Q  ;CAUTION: Short-circuit
 . S DTAR=^DVB(396.1,1,0),FDT(0)=$$FMTE^XLFDT(DT,"5DZ")
 . S HEAD="NOTICE OF DISCHARGE",HEAD1="FOR "_$P(DTAR,U,1)_" ON "_FDT(0)
 . I $D(^DVB(396.2,"B",DFN)) D
 . . S DFNIEN=$O(^DVB(396.2,"B",DFN,DFNIEN)),ADM=$P(^DVB(396.2,DFNIEN,0),U,3)
 . . I $D(^DGPM(+ADM,0)),$P(^(0),U,17)]"" S DCHPTR=$P(^DGPM(+ADM,0),U,17),DISCH=$S($P(^DGPM(DCHPTR,0),U,1)]"":$P(^(0),U,1),1:"") W ?($X+5),"Discharge date: ",$$FMTE^XLFDT(DISCH,"5DZ")
 . . I $P(^DVB(396.2,DFNIEN,0),U,7)'=DVBAD2 W *7,!!,"This does not belong to your RO.",!! H 3 Q
 . . I DFNIEN>0 S XDA=DFNIEN,DA=$P(^DVB(396.2,DFNIEN,0),U,1),ADMDT=$P(^DVB(396.2,DFNIEN,0),U,2),MB=$P(^(0),U,3)
 . . D REPRINT^DVBADSNT
 S DTAR=^DVB(396.1,1,0),FDT(0)=$$FMTE^XLFDT(DT,"5DZ")
 S HEAD="NOTICE OF DISCHARGE REPRINT",HEAD1="FOR "_$P(DTAR,U,1)_" ON "_FDT(0)
 D DEQUE^DVBADSRP
 Q
 ;
SDPP ; Report # 7 - Full (Patient Profile MAS) Report
 ;Parameters
 ;=============
 ; DFN : Patient Identification Number
 ; SDR : R/Range or A/All
 ; SDBD : Begining date
 ; SDED : Ending date
 ; SDP : Print the profile? 1 OR 0
 ; SDTYP(2) : Print appointments? 1 OR 0
 ; SDTYP(1) : Print add/edits? 1 or 0
 ; SDTYP(4) : Print enrollments? 1 or 0
 ; SDTYP(3) : Print dispositions? 1 OR 0
 ; SDTYP(7) : Print team information? 1 OR 0
 ; SDTYP(5) : Print means test? 1 OR 0
 ;
 N SDTYP,SDBD,SDED,SDACT,SDPRINT,SDYES,SDRANGE,SDBEG,SDEN
 S ^XTMP("JAP",$J,$$NOW^XLFDT(),"SDPP")=PARM
 S DFN=$P(PARM,"^",1),SDR=$P(PARM,"^",2),SDBD=$P(PARM,"^",3),SDED=$P(PARM,"^",4)
 S SDP=$P(PARM,"^",5),SDTYP(2)=$P(PARM,"^",6),SDTYP(1)=$P(PARM,"^",7)
 S SDTYP(4)=$P(PARM,"^",8),SDTYP(3)=$P(PARM,"^",9),SDTYP(7)=$P(PARM,"^",10),SDTYP(5)=$P(PARM,"^",11)
 D VAL^DVBAB82 Q:DVBERR
 S SDACT="",(SDYES,SDRANGE,SDPRINT)=0
 I SDR="R" S SDRANGE=1
 I SDP=1 S SDYES=1,SDPRINT=1
 I 'SDRANGE S (SDBD,SDBEG)=2800101,(SDED,SDEND)=$$ENDDT(),SDHDR=1
 D ENS^%ZISS
 S SDPRINT=1
 S:(SDTYP(2)=1) SDTYP(2)=""  ;appointments
 K:(SDTYP(2)=0) SDTYP(2)
 S:(SDTYP(1)=1) SDTYP(1)=""  ;add/edits
 K:(SDTYP(1)=0) SDTYP(1)
 I (SDTYP(4)=1) S SDTYP(4)="",SDACT=0  ;enrollments
 K:(SDTYP(4)=0) SDTYP(4)
 S:(SDTYP(3)=1) SDTYP(3)=""  ;dispositions
 K:(SDTYP(3)=0) SDTYP(3)
 S:(SDTYP(5)=1) SDTYP(5)=""  ;means test
 K:(SDTYP(5)=0) SDTYP(5)
 I SDTYP(7)=1 D  ;team information
 . S SDTYP(7)="",GBL="^TMP(""SDPP"","_$J_")"
 K:(SDTYP(7)=0) SDTYP(7)
 D PRINT^SDPPRT
 S VALMBCK="R"
 Q
 ;
DVBAXF ;CAPRI-21301 LT 11/06/2025 (Report #17-Finalized Report) RPC DVBAB REPORTS
 U IO
 N DVBFROM,DVBTO,DVBFDATE,DVBRDATE,DVBFINALBY,DVBIEN,DVBSUB,DVBTOT,DVBPTNM,DVBSSN,DVBREQLOC
 S (DVBFROM,DVBTO,DVBFDATE,DVBRDATE,DVBFINALBY,DVBIEN,DVBSUB,DVBTOT,DVBPTNM,DVBSSN,DVBREQLOC)=""
 I $G(PARM)'="" D
 . S X=$P(PARM,U,1) D ^%DT S:Y'=-1 DVBFROM=Y
 . S X=$P(PARM,U,2) D ^%DT S:Y'=-1 DVBTO=Y
 S:$G(DVBFROM)="" DVBFROM=0
 S:$G(DVBTO)="" DVBTO=99999999
 ;Print the HEADERS
 W !,?49,"TOTAL"
 W !,?0,"PATIENT",?31,"REQUESTING",?49,"DAYS TO",?62,"DATE OF",?75,"FINAL"
 W !,?0,"NAME",?17,"SSN",?31,"VARO",?49,"PROCESS",?62,"REQUEST",?75,"DATE",?87,"FINALIZED BY"
 W !,"------------------------------------------------------------------------------------------------------------------------------------",!!
 S DVBTOT=0
 S DVBFDATE=$$FMADD^XLFDT(DVBFROM,-1)
 F  S DVBFDATE=$O(^DVB(396,"F",DVBFDATE)) Q:(DVBFDATE>DVBTO)!(DVBFDATE="")  D
 .S DVBSUB=0
 .S DVBIEN="" F  S DVBIEN=$O(^DVB(396,"F",DVBFDATE,DVBIEN)) Q:DVBIEN=""  D
 ..S DVBPTNM=$E($$GET1^DIQ(396,DVBIEN,.01,"E"),1,15)
 ..S DVBSSN=$$GET1^DIQ(396,DVBIEN,2,"E")
 ..S DVBREQLOC=$E($$GET1^DIQ(396,DVBIEN,27,"E"),1,15)
 ..S DVBRDATE=$$GET1^DIQ(396,DVBIEN,23,"I")
 ..S DVBFINALBY=$E($$GET1^DIQ(396,DVBIEN,26,"E"),1,15)
 ..K X1,X2,X
 ..S X2=DVBRDATE,X1=DVBFDATE
 ..D ^%DTC
 ..S DVBSUB=DVBSUB+X
 ..W !,DVBPTNM
 ..W ?17,DVBSSN
 ..W ?31,DVBREQLOC
 ..W ?49,X
 ..W ?62,$$FMTE^XLFDT(DVBRDATE,"2D")
 ..W ?75,$$FMTE^XLFDT(DVBFDATE,"2D")
 ..W ?87,DVBFINALBY
 ..K X1,X2,X
 .W !,?49,"----------"
 .W !,"Sub-Total"
 .W ?49,DVBSUB
 .S DVBTOT=DVBTOT+DVBSUB
 W !,?49,"----------"
 W !,"Total"
 W ?49,DVBTOT
 Q
 ;
ENDDT() ;Calculate end date for "all" date
 N DVBAPPTS,DVBX
 S DVBAPPTS(1)=2800101,DVBAPPTS(4)=DFN,DVBAPPTS("SORT")="P"
 S DVBAPPTS("FLDS")=1,DVBAPPTS("MAX")=-1
 S DVBX=$S(($$SDAPI^SDAMA301(.DVBAPPTS)>0):$O(^TMP($J,"SDAMA301",DFN,0)),1:DT_.24)
 K ^TMP($J,"SDAMA301")
 Q DVBX
FORMAT ;CAPRI-28694 CP 8-20-26
 N DVBLINE,DVBDATA,DVBPART1,DVBPART2,DVBID,DVBIDLOAD,DVBPATID,DVBSSN
 S (DVBLINE,DVBDATA)=""
 F  S DVBLINE=$O(^TMP("DVBA",$J,1,DVBLINE),1) Q:DVBLINE=""  D 
 .S DVBDATA=$G(^TMP("DVBA",$J,1,DVBLINE))
 .I DVBDATA="" S ^TMP("DVBA",$J,1,DVBLINE)=DVBDATA Q
 .I $E(DVBDATA,1,5)'?4" "1U S ^TMP("DVBA",$J,1,DVBLINE)=DVBDATA Q
 .I $E(DVBDATA,1,5)?4" "1U D
 ..I DVBDATA[" VETERAN NAME " S ^TMP("DVBA",$J,1,DVBLINE)="    VETERAN NAME                     VETERAN ID         ADMIT DT    AUTH TO DATE" Q
 ..S DVBPART1=$E(DVBDATA,1,37),DVBPART2=$E(DVBDATA,54,$L(DVBDATA))
 ..S DVBID=$E(DVBDATA,38,48),DVBIDLOAD=""
 ..I DVBID?3N1"-"2N1"-"4N D
 ...I $E(DVBDATA,49)="P" S DVBID=DVBID_"P"
 ...S DVBSSN=$TR(DVBID,"- ","")
 ...S DFN=$O(^DPT("SSN",DVBSSN,""))
 ...S DVBPATID=$$ICNEDIPI^DVBASSNR1(DFN)
 ...I $P(DVBPATID,U,1)'="" S DVBIDLOAD="ICN: "_$P(DVBPATID,U,1)
 ...I $P(DVBPATID,U,1)="" S DVBIDLOAD="EDIPI: "_$P(DVBPATID,U,2)
 ...S DVBIDLOAD=$$LJ^XLFSTR(DVBIDLOAD,19," ")
 ..I DVBIDLOAD'="" S ^TMP("DVBA",$J,1,DVBLINE)=DVBPART1_DVBIDLOAD_DVBPART2
 .Q
 Q
RPID12  ;Tag block created for CAPRI-28684.  JD-9/1/26
 N DVBA,DVBB,DVBC,DVBD,DVBDFN,DVBEDI,DVBICN,DVBS,DVBSSN
 S DVBA=""
 F  S DVBA=$O(^TMP("DVBA",$J,1,DVBA)) Q:DVBA=""  D
 .S DVBB=$G(^TMP("DVBA",$J,1,DVBA)),DVBSSN=$E(DVBB,33,43),DVBD=""
 .I DVBSSN'?3N1"-"2N1"-"4N Q
 .I $E(DVBB,44)="P" S DVBSSN=DVBSSN_"P"
 .S DVBS=$TR(DVBSSN,"-",""),DVBDFN=$O(^DPT("SSN",DVBS,"")),DVBC=$$ICNEDIPI^DVBASSNR1(DVBDFN)
 .S DVBICN=$P(DVBC,U),DVBEDI=$P(DVBC,U,2)
 .I DVBICN'="" S DVBD="ICN: "_DVBICN
 .I DVBICN="",+DVBEDI'=0 S DVBD="EDIPI: "_DVBEDI
 .S DVBD=$$LJ^XLFSTR(DVBD,19," ")
 .S ^TMP("DVBA",$J,1,DVBA)=$E(DVBB,1,32)_DVBD_$E(DVBB,45,$L(DVBB))
 Q
