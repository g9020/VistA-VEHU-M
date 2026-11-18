DVBAB82 ;ALB/DJS - CAPRI DVBA REPORTS ; 01/24/12
 ;;2.7;AMIE;**42,90,100,119,156,149,179,181,184,185,192,196,193,252,258**;Apr 10, 1995;Build 27
 ;Per VHA Directive 2004-038, this routine should not be modified.
 ;Reference to PRNT^SROESPR in ICR #1203
 ;Reference to File 133 ^SRO(133) in ICR #2237
 ;ALB/RTW added subroutine VBACRPON to allow VBA reprint regardless of office
 ;Reference to FMTE^XLFDT in ICR #10103
 ;Reference to UP^XLFSTR in ICR #10104
 ;Reference to GETS^DIQ in ICR #10004
 ;Reference to ^%DTC in ICR #10000
 ;Reference to ^%DT in ICR #10003
 ;Reference to FIND1^DIC in ICR #10006
 Q
 ;
START(MSG,RPID,PARM,DVBSSNR) ; CALLED BY REMOTE PROCEDURE DVBAB REPORTS
 ;Parameters
 ;=============
 ; MSG  : Output - ^TMP("DVBA",$J)
 ; RPID : Report Identification Number
 ; PARM : Input parameters separated by "^"
 ; DVBSSNR : SSNR feature flag
 ;
 ; CAPRI-25097 CRA 7/28/2026
 N DVBHFS,DVBERR,DVBGUI,I,DVBADLMTD
 K ^TMP("DVBA",$J)
 S DVBGUI=1,(DVBERR,DVBADLMTD)=0,DVBHFS=$$HFS(),RPID=$G(RPID),DVBSSNR=$G(DVBSSNR)
 I RPID<1!(RPID>17) S DVBERR=1,^TMP("DVBA",$J,1)="0^Undefined Report ID" G END
 D HFSOPEN("DVBRP",DVBHFS,"W") I DVBERR G END
 I RPID=1 D CRMS G END
 I RPID=3 D CPRNT G END
 I RPID=11 D CNHRP G END  ;FNCNH Print Roster
 D CHECK I DVBERR G END  ;reports below require parameters
 I RPID=2 D CRRR G END
 I RPID=4 D CRPON^DVBAB82N(DVBSSNR) G END  ;Added the parameter for CAPRI-28634.  JD-7/30/26
 ;DVBA*196 - I6184115FY16 REMOVE CALL TO VBACRPON
 ;I RPID=4,$P(PARM,U,8)=0 D CRPON G END
 ;I RPID=4,$P(PARM,U,8)=1 D VBACRPON G END
 I RPID=5 D CIRPT G END
 I RPID=6 D DSRP^DVBAB82N G END
 I RPID=7 D SDPP^DVBAB82N G END
 I RPID=8 D SPRPT G END
 I RPID=9 D VIEW G END
 I RPID=10 D CNHDEOC G END  ;FBCNH Display Episode Of Care
 I RPID=12 D CNHRAD G END  ;FNCNH Report of Admissions/Discharges
 I RPID=13 D CNHSE90D G END  ;FNCNH Stays in Excess of 90 Days
 I RPID=14 D REQSTAT G END  ;REQUEST STATUS BY DATE RANGE
 I RPID=15 D DVBA8861 G END  ;FORM 28-8861 STATUS REPORT
 I RPID=16 D DVBACRRP G END ;MAS REPRINT 21-DAY CERT
 I RPID=17 D DVBAXF^DVBAB82N G END    ;Finalized Report
 ;
END D HFSCLOSE("DVBRP",DVBHFS)
 D FIXLEN   ;CAPRI-28635 JCS 08/06/2026
 I $G(RPID)=11,DVBSSNR=1 D FORMAT^DVBAB82N ;CAPRI-28694 CP 8-20-26
 I $G(RPID)=12,DVBSSNR=1 D RPID12^DVBAB82N ;CAPRI-28684.  JD-9/1/26
 I ($G(DVBADLMTD)&('+DVBERR)) D  Q  ;Create delimited output if no errors
 .D DELIM  ;CAPRI-28685 CRA 7/23/2026
 .S I=0 F  S I=$O(^TMP("DVBADLMTD",$J,I)) Q:I=""  D
 ..I $G(^TMP("DVBADLMTD",$J,I))["##FFFF##" S ^TMP("DVBADLMTD",$J,I)=$TR(^TMP("DVBADLMTD",$J,I),"##FFFF##","")
 .S MSG=$NA(^TMP("DVBADLMTD",$J))
 ;Replace "##FFFF##" with Form Feeds - code needed for LINUX environments
 S I=0 F  S I=$O(^TMP("DVBA",$J,1,I)) Q:'I  D
 .S:^TMP("DVBA",$J,1,I)["##FFFF##" ^TMP("DVBA",$J,1,I)=$P(^TMP("DVBA",$J,1,I),"##FFFF##")_$C(13,12)_$P(^TMP("DVBA",$J,1,I),"##FFFF##",2)
 .S ^TMP("DVBA",$J,1,I)=^TMP("DVBA",$J,1,I)_$C(13)
 .S:^TMP("DVBA",$J,1,I)["$END" ^TMP("DVBA",$J,1,I)=""
 S MSG=$NA(^TMP("DVBA",$J))
 I ($G(RPID)=5)&($G(DVBADLMTR)=",") S MSG=$NA(^TMP("INSUFF",$J))
 Q
 ;
DELIM ;Route delimited output CAPRI-28685 CRA 7/23/2026
 I RPID=13,+$G(DVBSSNR)=1 D DLMTRPT^DVBACNH90(RPID) Q
 D DLMTRPT^DVBAB82D(RPID)
 Q
 ;
CHECK ; VALIDATE INPUT PARAMETERS
 I $G(PARM)="" S DVBERR=1,^TMP("DVBA",$J,1)="0^Undefined Input Parameters"
 Q
 ;
VIEW ; Report # 9 - View Registration Data Report
 ; Parameters
 ; ==========
 ; DFN : Patient Identification Number
 ;
 U IO
 S DFN=$P(PARM,"^",1)
 D VAL Q:DVBERR
 D EN1^DGRP
 Q
 ;
SPRPT ; Report # 8 - OP(Operation Report)
 ;Parameters
 ;=============
 ; DFN : Patient Identification Number
 ; DVBRTN : Select Operation
 ;
 ;CAPRI-11150;JCS;06/27/2024
 ;  Report re-write due to interference with RPC Broker
 ;
 N DFN,DVBRTN,DVBSITE,DVBSINED,DVBSTAT,DVBDTITL,DVBTIU
 I $O(^SRO(133,1))'="B" S DVBSITE=1
 S DFN=$P(PARM,"^",1),DVBRTN=$P(PARM,"^",2)
 D VAL Q:DVBERR
 S DVBSINED=0,DVBSTAT="",DVBTIU=$P($G(^SRF(DVBRTN,"TIU")),"^")
 I $G(DVBTIU) S DVBSTAT=$$STATUS^SROESUTL(DVBTIU) S:DVBSTAT=7 DVBSINED=1
 I $G(DVBSINED) S DVBTIU=$P($G(^SRF(DVBRTN,"TIU")),"^") I $G(DVBTIU) D PRNT^SROESPR(DVBRTN,DVBTIU,"Operation Report") Q
 I 'DVBSINED W !!," * * The Operation Report for this case is not yet available. * *"
 K ^TMP("SROP",$J),SRPARM,DVBDIRY
 Q
 ;
CIRPT ; Report # 5 - Insufficient Exam Report
 ;Parameters
 ;=============
 ; RPTTYPE : D/Detailed or S/Summary
 ; BEGDT : Beginning date $H/FileMan
 ; ENDDT : Ending date $H/FileMan
 ; RESANS : Insufficient Reason
 ; DVBAPRTY : Priority of Exam Code
 ;    AO  : Agent Orange
 ;    BDD : Benefits Delivery at Discharge / Quick Start
 ;    IDES : Integrated Disability Evaluation System
 ;    ALL : All Others (Original Report w/ all codes except the above)
 ; DVBADLMTR: 0=non-delimited format, ","=delimiter for .csv file for EXCEL
 ;
 N DVBAPRTY,RPTTYPE,BEGDT,ENDDT,RESANS
 U IO
 S RPTTYPE=$P(PARM,"^",1),BEGDT=$P(PARM,"^",2),ENDDT=$P(PARM,"^",3),RESANS=""
 S DVBADLMTR=$P(PARM,"^",6),DVBADLMTR=$S(DVBADLMTR=1:",",1:0)
 S ENDDT=ENDDT_".2359"
 I RPTTYPE="S" D SUM^DVBCIRP2 Q
 I RPTTYPE="D" D
 . D INREAS
 . Q:($D(^TMP("DVBA",$J,1)))  ;invalid reason sent
 . D EXMTPE,DETAIL^DVBCIRP2
 Q
 ;
EXMTPE ;exam types (retrieve all for filter)
 N DVBAXIFN
 F DVBAXIFN=0:0 S DVBAXIFN=$O(^DVB(396.6,DVBAXIFN)) Q:+DVBAXIFN=0  DO
 . S ^TMP($J,"XMTYPE",DVBAXIFN)=""
 Q
INREAS ;insufficient reason (validate specific or retrieve all)
 N DVBAXIFN
 D:(RESANS="")  ;use all insufficient reasons
 .F DVBAXIFN=0:0 S DVBAXIFN=$O(^DVB(396.94,DVBAXIFN)) Q:+DVBAXIFN=0  DO
 .. S DVBAARY("REASON",DVBAXIFN)=""
 ;D:(RESANS'="")  ;use specific insufficient reason
 ;.I ('$D(^DVB(396.94,+RESANS))) D  ;validate IEN
 ;..S DVBERR=1,^TMP("DVBA",$J,1)="0^Invalid Insufficient Reason IEN"
 ;.E  S DVBAARY("REASON",+RESANS)=""
 Q
 ;
CRMS ; Report # 1 - Regional Office 21- day Certificate Printing Report.
 ; No Parameters
 ;
 U IO
 D START^DVBACRMS(DVBSSNR)   ;CAPRI-28686 JCS 08/31/2026
 Q
 ;
CRRR ; Report # 2 - Reprint a 21 - day Certificate for the RO
 ;Parameters
 ;=============
 ; DVBSEL : Select one of the following:
 ;       N         Patient Name
 ;       D         ORIGINAL PROCESSING DATE
 ; SDATE : ORIGINAL PROCESSING date - $H/FileMan
 ; XDA : Patient IEN
 ;
 U IO
 S DVBSEL=$P(PARM,"^",1),SDATE=$P(PARM,"^",2),XDA=$P(PARM,"^",3)
 I "^D^N^"'[DVBSEL S DVBERR=1,^TMP("DVBA",$J,1)="0^Incorrect Data Type" Q
 I DVBSEL="D" D  I DVBERR Q
 . I SDATE="" S DVBERR=1,^TMP("DVBA",$J,1)="0^Undefined Date" Q
 . S %DT="X" S X=SDATE D ^%DT I Y<0 D  Q
 . . S DVBERR=1,^TMP("DVBA",$J,1)="0^Incorrect Date Format"
 I DVBSEL="N" D  I DVBERR Q
 . I XDA="" S DVBERR=1,^TMP("DVBA",$J,1)="0^Undefined Patient IEN" Q
 . S DIC=2,DIC(0)="NZX",X=XDA D ^DIC I Y<0 D  I DVBERR Q
 . . S DVBERR=1,^TMP("DVBA",$J,1)="0^Invalid Patient Name."
 . S DFN=XDA
 D INIT^DVBACRRR I 'CONT Q
 D HDR^DVBACRRR,DATA^DVBACRRR
 Q
 ;
CPRNT ; Report # 3 - Print C&P Final Report (manual) Report
 ; No Parameters
 ;
 S XDD=^DD("DD"),$P(ULINE,"_",70)="_",Y=DT
 X XDD S DVBCDT(0)=Y,PGHD="Compensation and Pension Exam Report",DVBCSITE=$S($D(^DVB(396.1,1,0)):$P(^(0),U,1),1:"Not Specified")
 D START^DVBCPRNT(DVBSSNR)   ;CAPRI-28689 JCS 08/25/2026
 Q
VAL ; VALIDATE PATIENT
 I $G(DFN)="" S DVBERR=1,^TMP("DVBA",$J,1)="0^Undefined Patient IEN" G END
 S DIC=2,DIC(0)="NZX",X=DFN D ^DIC
 I Y<0 S DVBERR=1,^TMP("DVBA",$J,1)="0^Invalid Patient Name." G END
 Q
 ;
VALDATE(DVBADTE) ;Validate Date
 ;dates must be valid internal FileMan format
 N X,Y,%DT
 S %DT="X",X=DVBADTE D ^%DT
 S:(Y=-1) DVBERR=1,^TMP("DVBA",$J,1)="0^Invalid FileMan formatted date."
 Q
 ;
CNHDEOC ; Report #10 - FBCNH Display Episode of Care
 ; Parameters
 ; ========== CAPRI-29087 CRA 9/2/2026
 ;   DFN : IEN in PATIENT (#2) file
 ;   IFN : IEN in FEE CNH ACTIVITY (#162.3) file
 ;
 U IO
 N DFN,IFN
 S DFN=$P(PARM,U,1),IFN=$P(PARM,U,2)
 I $G(DVBSSNR)=1 D DECRPT^DVBNHDEC(DFN,IFN) Q   ;SSNR CAPRI-29087 CRA 9/2/2026
 D ^FBNHDEC  ;DBIA#: 5566
 Q
 ;
CNHRP ; Report #11 - FBCNH Roster Print
 ; Parameters
 ; ==========
 ;   DVBADLMTD : 0 (Standard) or 1 (Delimited)
 ; 
 U IO
 S DVBADLMTD=+$P($G(PARM),U)
 D START^FBNHROS  ;DBIA#: 5566
 Q
 ;
CNHRAD ; Report #12 - FBCNH Report of Admissions/Discharges
 ; Parameters
 ; ==========
 ;   BEGDATE   : Start date in FM format
 ;   ENDDATE   : End date in FM format
 ;   DVBADLMTD : 0 (Standard) or 1 (Delimited)
 ;
 U IO
 N BEGDATE,ENDDATE
 S BEGDATE=$P(PARM,U,1),ENDDATE=$P(PARM,U,2)
 S DVBADLMTD=+$P(PARM,U,3)
 D VALDATE(BEGDATE),VALDATE(ENDDATE)
 D:('+DVBERR) START^FBNHAMIE  ;DBIA#: 5566
 Q
 ;
CNHSE90D ; Report #13 - FBCNH Stays in Excess of 90 Days
 ; Parameters
 ; ==========
 ;   FBDT      : Effective date in FM format
 ;   DVBADLMTD : 0 (Standard) or 1 (Delimited)
 ;
 U IO
 N FBDT
 S FBDT=$P(PARM,U,1),DVBADLMTD=+$P(PARM,U,2)
 D VALDATE(FBDT)
 I +DVBERR Q
 I DVBSSNR=1 D START^DVBACNH90(FBDT,DVBADLMTD) Q
 D START^FBNHAMI2  ;DBIA#: 5566
 Q
 ;
HFS() ; -- get hfs file name
 N H
 S H=$H
 Q "DVBA_"_$J_"_"_$P(H,",")_"_"_$P(H,",",2)_".DAT"
 ;
HFSOPEN(HANDLE,DVBHFS,DVBMODE) ; Open File
 S DVBDIRY=$$GET^XPAR("DIV","DVB HFS SCRATCH")
 ;I DVBDIRY="" S ECERR=1 D  Q
 ;. S ^TMP("DVBA",$J,1)="0^A scratch directory for reports doesn't exist"
 D OPEN^%ZISH(HANDLE,,DVBHFS,$G(DVBMODE,"W")) D:POP  Q:POP
 .S DVBERR=1,^TMP("DVBA",$J,1)="0^Unable to open file "
 S IOF="$$IOF^DVBAB82"   ;resets screen position and adds page break flag - added to deal with Linux environments.
 Q
 ;
HFSCLOSE(HANDLE,DVBHFS) ;Close HFS and unload data
 N DVBDEL,X,%ZIS
 D CLOSE^%ZISH(HANDLE)
 S DVBDEL(DVBHFS)=""
 S ROOT=$NA(^TMP("DVBA",$J,1))
 K:('+DVBERR) @ROOT
 S X=$$FTG^%ZISH(,DVBHFS,$NA(@ROOT@(1)),4)
 S X=$$DEL^%ZISH(,$NA(DVBDEL))
 Q
 ;
IOF() ;used to reset position and insert page break flag when @IOF is executed.
 S $X=0,$Y=0
 Q "##FFFF##"_$C(13,10)
 ;
REQSTAT ; Report #14 - Request Status by Date Range
 ; Parameters
 ; ==========
 ; BEGDAT        : Start date in FM format
 ; ENDDAT        : End date in FM format
 ; REQSTAT       : Request Status filter
 ; ISDELIM       : 0 (Standard format); 1 (Delimited format)
 ; ISNODT        : 0 (Use date range); 1 (Ignore date range)
 U IO
 N BEGDAT,ENDDAT,REQSTAT,ISDELIM,ISNODT   ;CAPRI-28635 JCS 08/06/2026
 S BEGDAT=$P(PARM,U,1),ENDDAT=$P(PARM,U,2)
 S REQSTAT=$P(PARM,U,3),ISDELIM=$P(PARM,U,4),ISNODT=$P(PARM,U,5)
 D VALDATE(BEGDAT),VALDATE(ENDDAT)
 D:('+DVBERR) REQSTAT^DVBARSBD(BEGDAT,ENDDAT,REQSTAT,ISDELIM,ISNODT,DVBSSNR)  ;CAPRI-28635 JCS 08/06/2026
 Q
 ;
DVBA8861 ; Report #15 - Form 28-8861 Status Report
 ; Parameters
 ; ==========
 ; BEGDAT  -  Start date in FM format
 ; ENDDAT  -  End date in FM format
 ; ROSTAT  -  Regional Office filter
 ; REQSTAT -  Request Status filter
 ; DELIMTER - 0 (Standard format); 1 (Delimited format)
 ;
 U IO
 N BEGDAT,ENDDAT,ROSTAT,REQSTAT,DELIMTER
 S BEGDAT=$P(PARM,U,1),ENDDAT=$P(PARM,U,2)
 S ROSTAT=$P(PARM,U,3),REQSTAT=$P(PARM,U,4),DELIMTER=$P(PARM,U,5)
 D VALDATE(BEGDAT),VALDATE(ENDDAT)
 D:('+DVBERR) STATRPT^DVBA8861(BEGDAT,ENDDAT,ROSTAT,REQSTAT,DELIMTER,DVBSSNR) ;CAPRI-28694 CP 8-20-26
 Q
 ;
DVBACRRP ;CAPRI-21995 LT 12/02/2025 Report (#16-Reprint a 21-day Certificate for the MAS) RPC DVBAB REPORTS
 N DVBSEL,SDATE,XDA,CONT
 S DVBSEL=$P(PARM,"^",1),SDATE=$P(PARM,"^",2),XDA=$P(PARM,"^",3)
 I "^D^N^"'[("^"_DVBSEL_"^") S DVBERR=1,^TMP("DVBA",$J,1)="0^Incorrect Data Type" Q
 I DVBSEL="D" D  I DVBERR Q
 . I SDATE="" S DVBERR=1,^TMP("DVBA",$J,1)="-1^Undefined Date" Q
 . S %DT="X" S X=SDATE D ^%DT I Y<0 D  Q
 . . S DVBERR=1,^TMP("DVBA",$J,1)="-1^Incorrect Date Format"
 I DVBSEL="N" D  I DVBERR Q
 . I XDA="" S DVBERR=1,^TMP("DVBA",$J,1)="-1^Undefined Patient IEN" Q
 . I '$$FIND1^DIC(2,"","AX",XDA) S DVBERR=1,^TMP("DVBA",$J,1)="-1^Invalid Patient" Q
 D INIT^DVBACRRP I 'CONT Q
 U IO
 D DATA^DVBACRRP
 Q
FIXLEN  ;Fix overflow length issue CAPRI-28635 JCS 08/06/2026
 I $G(RPID)'=14 Q
 N DVBIDX,DVBIDX2,DVBSTR
 S (DVBIDX,DVBIDX2)=""
 F  S DVBIDX=$O(^TMP("DVBA",$J,1,DVBIDX)) Q:DVBIDX=""  D
 . F  S DVBIDX2=$O(^TMP("DVBA",$J,1,DVBIDX,"OVF",DVBIDX2)) Q:DVBIDX2=""  D
 .. S DVBSTR=$G(^TMP("DVBA",$J,1,DVBIDX,"OVF",DVBIDX2))
 .. K ^TMP("DVBA",$J,1,DVBIDX,"OVF",DVBIDX2)
 .. I DVBSTR'="" S ^TMP("DVBA",$J,1,DVBIDX)=$G(^TMP("DVBA",$J,1,DVBIDX))_DVBSTR
 Q
