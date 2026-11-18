DGDODRU ;BIR/JFW - IAM/MPI Remote Update of DOD Data ; 7/22/26 2:09pm
 ;;5.3;Registration;**1169**;Aug 13, 1993;Build 3
 ;
 ;**1169, Story VAMPI-36348 (jfw) - Remote Update of DOD Data from TK via MPI
 ;  RPC: [DG MPI DOD UPDATER]
 ;   REQUIRED:
 ;     DODATA("SourceID") - Patient File (#2) Internal Entry Number
 ;     DODATA("DOD") - Date of Death (HL7 Format) 
 ;                     Note: "@" if deletion
 ;
 ;   OPTIONAL:
 ;     DODATA("DODSource") - Source of Notification (#47.76)
 ;     DODATA("DODDocType") - Supporting Document Type (#47.75)
 ;     
 ;  RETURN:
 ;    Success:  1 
 ;       Fail: -1 ^ <Appropriate Error Message>
UPDOD(RETURN,DODATA) ;TK remotely update DOD Info via RPC
 N DFN,DODOLD,DODNEW,DIE,DA,DR,DGDR,DGUPDT,DGI,DGSRC,DGDOC,DGEB,DGRSLT,X,DGIAMRUP
 S RETURN=1,(DA,DFN)=$G(DODATA("SourceID"))
 I $D(^DPT(DFN,-9)) S RETURN="-1^Patient Record is merged ("_DFN_")"  Q
 I '$D(^DPT(DFN,0)) S RETURN="-1^Unable to find Patient from SourceID ("_DFN_")"  Q
 S DODOLD=$G(^DPT(DFN,.35)),DODNEW=$G(DODATA("DOD"))
 I DODNEW="" S RETURN="-1^Date of Death cannot be NULL"  Q
 S DGEB=$$FIND1^DIC(200,"","B","PSUSER,APPLICATION PROXY")  ;[Supported] ICR#10060
 S:('DGEB) DGEB=""
 ;DOD Info Deletion
 I (DODNEW="@") D  Q
 .S (DGDR(2,DFN_",",.351),DGDR(2,DFN_",",.352),DGDR(2,DFN_",",.353),DGDR(2,DFN_",",.357),DGDR(2,DFN_",",.358))="@"
 .S DGDR(2,DFN_",",.354)=$$NOW^XLFDT,DGDR(2,DFN_",",.355)=DGEB
 .L +^DPT(DFN,.35):30 I '$T S RETURN="-1^Unable to get a lock to edit record."  Q
 .D FILE^DIE("","DGDR")  ;[Supported] ICR#2053
 .L -^DPT(DFN,.35)
 ;Add/Update DOD Info
 S DODNEW=$$HL7TFM^XLFDT(DODNEW) I DODNEW<0 S RETURN="-1^Invalid Date of Death"  Q  ;[Supported] ICR#10103
 ;Verify valid Source of Notification if passed
 S DGSRC=$P(DODOLD,"^",3)
 I $G(DODATA("DODSource"))]"" D  Q:('+DGRSLT)
 .D CHK^DIE(2,.353,"E",DODATA("DODSource"),.DGRSLT)  ;[Supported] ICR#2053
 .S DGSRC=DGRSLT I '+DGSRC S RETURN="-1^Invalid Source of Notification"
 I '+DGSRC S RETURN="-1^Source of Notification required"  Q
 ;Verify valid DOCType if passed
 S DGDOC=$P(DODOLD,"^",7)
 I $G(DODATA("DODDocType"))]"" D  Q:('+DGRSLT)
 .K DGRSLT D CHK^DIE(2,.357,"E",DODATA("DODDocType"),.DGRSLT)  ;[Supported] ICR#2053
 .S DGDOC=DGRSLT I '+DGDOC S RETURN="-1^Invalid Supporting Document Type"
 I (('+DGDOC)&(DODATA("DODSource")'="NCA")) S RETURN="-1^Supporting Document Type required"  Q
 S:(DODATA("DODSource")="NCA") DGDOC=""  ;Doc not applicable for NCA Source!
 ;Check Source against Doc if either changed (Currently NOT implementing check)
 ;I ((DGDOC'=$P(DODOLD,"^",7))!(DGSRC'=$P(DODOLD,"^",3))) D  Q:(+RETURN<0)
 ;.S:('$D(^DG(47.761,"AD",DGSRC,DGDOC,1))) RETURN="-1^Invalid Document Type for the Source."
 S DODNEW=DODNEW_"^^"_DGSRC_"^^^^"_DGDOC_"^"_$S($P(DODOLD,"^",8)]"":"@",1:"")
 ;
 S DR="",DGUPDT=0
 F DGI=1,3,7,8 I $P(DODOLD,"^",DGI)'=$P(DODNEW,"^",DGI),$L($P(DODNEW,"^")) S DGUPDT=1
 I DGUPDT F DGI=1,3,7,8 S DR=DR_".35"_DGI_"///"_$P(DODNEW,"^",DGI)_";"
 I $L(DR) D  Q:(+RETURN<0)
 .L +^DPT(DFN,.35):30 I '$T S RETURN="-1^Unable to get a lock to edit record."  Q
 .S DIE="^DPT(",(^TMP("DEATH",$J),DGIAMRUP)=1 D ^DIE,DISCHRGE
 .L -^DPT(DFN,.35)
 S X=$P(DODNEW,"^")
 I $P(DODOLD,"^")'=$P(DODNEW,"^") D XFR^DGDEATH
 K ^TMP("DEATH",$J)
 Q
 ;
DISCHRGE ;Modeled after DGDEATH
 N FDA
 S FDA(2,DFN_",",.354)=$$NOW^XLFDT
 S FDA(2,DFN_",",.355)=DGEB
 D FILE^DIE(,"FDA",)
 Q
 ;
