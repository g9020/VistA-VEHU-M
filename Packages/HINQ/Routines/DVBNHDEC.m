DVBNHDEC ;ALB/CRA - CNH Display Episode of Care SSNR ;09/08/2026
 ;;2.7;AMIE;**258**;Apr 10, 1995;Build 27
 ; Recreation of FBNHDEC in DVB for SSNR route
 ; Per VHA Directive 6402 this routine should not be modified
 ; Reference to File 2 in ICR #10035
 ; Reference to Fields .01,2,5,6,7 in File #162.3 in ICR #7661
 Q
 ;CAPRI-29087 CRA 9/2/2026
DECRPT(DFN,IFN)  ;entry - RPID 10,CNH Display Episode of Care
 ; DFN    : IEN in PATIENT (#2) file
 ; IFN    : IEN in FEE CNH ACTIVITY (#162.3) file
 N J,DVBAAAD,DVBTYPE,DVBPDT
 D HED
 F J=0:0 S J=$O(^FBAACNH("AC",IFN,J)) Q:J'>0  I $D(^FBAACNH(J,0)) D
 . D:$Y>(IOSL+4) HED
 . S DVBAAAD=$$GET1^DIQ(162.3,J,.01,"I")  ;date/time (internal)
 . S DVBTYPE=$$GET1^DIQ(162.3,J,2,"I")    ;activity type A/T/D
 . S DVBPDT=$$PDATE(DVBAAAD)
 . D ADD:DVBTYPE="A",TRAN:DVBTYPE="T",DIS:DVBTYPE="D"
 . Q
 Q
 ;
ADD W !,DVBPDT,?26,"Admission",?40,$$GET1^DIQ(162.3,J,5,"E") Q  ;ADMISSION TYPE
TRAN W !,DVBPDT,?26,"Transfer",?40,$$GET1^DIQ(162.3,J,6,"E") Q  ;TRANSFER TYPE
DIS W !,DVBPDT,?26,"Discharge",?40,$$GET1^DIQ(162.3,J,7,"E") Q  ;DISCHARGE TYPE
 ;
HED ;header + pagination
 N DVBNAM,DVBICN
 S DVBNAM=$P($G(^DPT(DFN,0)),U,1)
 ; SSNR ON: No SSN displayed - show ICN in place of SSN
 S DVBICN=$$GETICN(DFN)
 W @IOF,"Veteran: ",DVBNAM,?43,"ICN: ",DVBICN,!,?5,"Date/Time",?25,"Transaction",?42,"Type",!
 Q
PDATE(Y) ;full-month date/time (verbatim from PDATE^FBAAUTL)
 N FBPDT
 S FBPDT=$P("January^February^March^April^May^June^July^August^September^October^November^December","^",$E(Y,4,5))_" "_$S(Y#100:$J(Y#100\1,2)_", ",1:"")_(Y\10000+1700)_$S(Y#1:"   "_$E(Y_0,9,10)_":"_$E(Y_"000",11,12),1:"")
 Q FBPDT
GETICN(DVBDFN) ;ICN Pull via DVBASSNR1 - piece 1 of ICN^EDIPI
 Q $P($$ICNEDIPI^DVBASSNR1(+$G(DVBDFN)),U)
