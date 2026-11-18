PSS269P ;HDSO/DSK - PSS*1.0*269 Post-Install; Nov 13, 2025@16:45
 ;;1.0;PHARMACY DATA MANAGEMENT;**269**;9/30/97;Build 6
 ;
 Q
 ;
EN ;
 ;Adding synonyms to the PHARMACOGENOMIC PHENOTYPES (#51.28) file
 N XUMF,DA,DIC,X,PSSIEN,PSSFLG,PSSDATA
 S XUMF=1,DIC(0)="L",PSSFLG=0
 F PSSIEN="LOW RISK","NORMAL ACTIVITY","INCREASED RISK OF AMINOGLYCOSIDE-INDUCED HEARING LOSS","MALIGNANT HYPERTHERMIA SUSCEPTIBILITY" D
 . S DA(1)=$O(^PS(51.28,"B",PSSIEN,""))
 . S DIC="^PS(51.28,"_DA(1)_",1,"
 . ;
 . I PSSIEN="LOW RISK" D  Q
 . . F X="NORMAL RISK OF CERTAIN HYPERSENSITIVITY REACTION","NORMAL RISK OF CERTAIN ADVERSE DRUG REACTION" D
 . . . ;Adding check for field test sites on the "B" cross reference and PSSFLG
 . . . ;so they can install the released version of the patch.
 . . . ;Otherwise, duplicate entries would occur.
 . . . I '$D(^PS(51.28,DA(1),1,"B",$E(X,1,30))) D FILE
 . ;
 . I PSSIEN="NORMAL ACTIVITY" S X="NORMAL" I '$D(^PS(51.28,DA(1),1,"B",$E(X,1,30))) D FILE Q
 . ;
 . I PSSIEN["INCREASED" S X="INCREASED RISK OF AMINOGLYCOSIDE-INDUCED HEARING LOSS (AIHL)" D  Q
 . . I '$D(^PS(51.28,DA(1),1,"B",$E(X,1,30))) D FILE
 . ;
 . I PSSIEN["MALIGNANT" S X="MALIGNANT HYPERTHERMIA SENSITIVITY OR MHS" D
 . . I '$D(^PS(51.28,DA(1),1,"B",$E(X,1,30))) D FILE
 D MAIL
 D BMES^XPDUTL("PSS*1.0*269 post-install routine complete.")
 Q
 ;
FILE ;
 N Y
 D FILE^DICN
 S PSSFLG=1
 S PSSDATA(DA(1),+$G(Y))=X
 Q
 ;
MAIL ;
 N PSSXTMP,PSSTEXT,PSSMY,PSSSUB,PSSMIN,PSSX,PSSZ,PSSIEN
 S PSSXTMP="PSS*1.0*269 POST INSTALL MESSAGE"
 ;Kill in case post-install routine is run several times during testing.
 K ^XTMP(PSSXTMP)
 S ^XTMP(PSSXTMP,0)=$$FMADD^XLFDT(DT,366)_"^"_DT_"^PSS*1.0*269 Post-Install Message"
 S ^XTMP(PSSXTMP,1)="The post-install routine for PSS*1.0*269 has completed."
 S ^XTMP(PSSXTMP,2)=" "
 S ^XTMP(PSSXTMP,3)="Synonyms have been added to the PHARMACOGENOMIC PHENOTYPES (#51.28) file."
 S ^XTMP(PSSXTMP,4)="Each file entry and IEN (Internal Entry Number) is listed below along with"
 S ^XTMP(PSSXTMP,5)="the added synonyms."
 S ^XTMP(PSSXTMP,6)=" "
 ;Lines below for test sites so that they can install the released version of the patch.
 ;The lines will be overlaid if synonyms were added during install.
 S ^XTMP(PSSXTMP,7)="No changes made since PSS*1.0*269 was previously installed and"
 S ^XTMP(PSSXTMP,8)="all synonyms are on file."
 S PSSX=7,(PSSIEN,PSSZ)=0
 F  S PSSIEN=$O(PSSDATA(PSSIEN)) Q:'PSSIEN  D
 . S ^XTMP(PSSXTMP,PSSX)="    "_$P($G(^PS(51.28,PSSIEN,0)),"^")_" (#"_PSSIEN_")"
 . S PSSX=PSSX+1
 . F  S PSSZ=$O(PSSDATA(PSSIEN,PSSZ)) D:'PSSZ LINE Q:'PSSZ  D
 . . S ^XTMP(PSSXTMP,PSSX)="      Synonym: "_PSSDATA(PSSIEN,PSSZ)
 . . S PSSX=PSSX+1
 S PSSTEXT="^XTMP("""_PSSXTMP_""")"
 F  S PSSIEN=$O(^XUSEC("PSNMGR",PSSIEN)) Q:'PSSIEN  S PSSMY(PSSIEN)=""
 S PSSMY(DUZ)=""
 S PSSSUB="PSS*1.0*269 Post-Install Information"
 S PSSMIN("FROM")="PSS*1.0*269 Post-Install"
 D SENDMSG^XMXAPI(DUZ,PSSSUB,PSSTEXT,.PSSMY,.PSSMIN,"","")
 Q
 ;
LINE ;
 S ^XTMP(PSSXTMP,PSSX)=" "
 S PSSX=PSSX+1
 Q
 ;
BACKOUT ;
 N PSSXTMP,XUMF,DA,DIC,DIK,PSSDATA,PSSN,PSSIEN,PSSX,PSSZ,PSSTEXT,PSSMY,PSSSUB,PSSMIN
 S PSSXTMP="PSS*1.0*269 BACKOUT"
 ;Kill ^XTMP("PSS*1.0*269 BACKOUT") in case backout performed several
 ;times during testing.
 K ^XTMP(PSSXTMP)
 S ^XTMP(PSSXTMP,0)=$$FMADD^XLFDT(DT,366)_"^"_DT_"^PSS*1.0*269 backed out by DUZ "_$G(DUZ)
 S ^XTMP(PSSXTMP,1)="The backout of PSS*1.0*269 has completed."
 S ^XTMP(PSSXTMP,2)=$$GET1^DIQ(200,DUZ,.01)_" performed the backout."
 S ^XTMP(PSSXTMP,3)=" "
 S ^XTMP(PSSXTMP,4)="Synonyms have been deleted from the PHARMACOGENOMIC PHENOTYPES"
 S ^XTMP(PSSXTMP,5)="(#51.28) file. Each file entry and IEN (Internal Entry Number) is"
 S ^XTMP(PSSXTMP,6)="listed below along with the deleted synonyms."
 S ^XTMP(PSSXTMP,7)=" "
 S PSSX=8,XUMF=1,DIC(0)="L"
 F PSSIEN="LOW RISK","NORMAL ACTIVITY","INCREASED RISK OF AMINOGLYCOSIDE-INDUCED HEARING LOSS","MALIGNANT HYPERTHERMIA SUSCEPTIBILITY" D
 . S DA(1)=$O(^PS(51.28,"B",PSSIEN,""))
 . S DIK="^PS(51.28,"_DA(1)_",1,"
 . ;
 . I PSSIEN="LOW RISK" D  Q
 . . F PSSN="NORMAL RISK OF CERTAIN HYPERSENSITIVITY REACTION","NORMAL RISK OF CERTAIN ADVERSE DRUG REACTION" D
 . . . S DA=$O(^PS(51.28,DA(1),1,"B",$E(PSSN,1,30),"")) Q:'DA 
 . . . D ^DIK
 . . . S PSSDATA(DA(1),DA)=PSSN
 . ;
 . I PSSIEN="NORMAL ACTIVITY" S PSSN="NORMAL" D  Q
 . . S DA=$O(^PS(51.28,DA(1),1,"B",$E(PSSN,1,30),"")) Q:'DA
 . . D ^DIK
 . . S PSSDATA(DA(1),DA)=PSSN
 . ;
 . I PSSIEN["INCREASED" S PSSN="INCREASED RISK OF AMINOGLYCOSIDE-INDUCED HEARING LOSS (AIHL)" D  Q
 . . S DA=$O(^PS(51.28,DA(1),1,"B",$E(PSSN,1,30),"")) Q:'DA
 . . D ^DIK
 . . S PSSDATA(DA(1),DA)=PSSN
 . ;
 . I PSSIEN["MALIGNANT" S PSSN="MALIGNANT HYPERTHERMIA SENSITIVITY OR MHS" D
 . . S DA=$O(^PS(51.28,DA(1),1,"B",$E(PSSN,1,30),"")) Q:'DA
 . . D ^DIK
 . . S PSSDATA(DA(1),DA)=PSSN
 . ;
 S (PSSIEN,PSSZ)=""
 F  S PSSIEN=$O(PSSDATA(PSSIEN)) Q:'PSSIEN  D
 . S ^XTMP(PSSXTMP,PSSX)="    "_$P($G(^PS(51.28,PSSIEN,0)),"^")_" (#"_PSSIEN_")"
 . S PSSX=PSSX+1
 . F  S PSSZ=$O(PSSDATA(PSSIEN,PSSZ)) D:'PSSZ BLINE Q:'PSSZ  D
 . . S ^XTMP(PSSXTMP,PSSX)="      Synonym: "_PSSDATA(PSSIEN,PSSZ)
 . . S PSSX=PSSX+1
 S PSSTEXT="^XTMP("""_PSSXTMP_""")"
 S PSSIEN=""
 F  S PSSIEN=$O(^XUSEC("PSNMGR",PSSIEN)) Q:'PSSIEN  S PSSMY(PSSIEN)=""
 S PSSMY(DUZ)=""
 S PSSSUB="PSS*1.0*269 Backout Information"
 S PSSMIN("FROM")="PSS*1.0*269 Backout"
 D SENDMSG^XMXAPI(DUZ,PSSSUB,PSSTEXT,.PSSMY,.PSSMIN,"","")
 W !!,"Backout of PSS*1.0*269 is complete."
 Q
 ;
BLINE ;
 S ^XTMP(PSSXTMP,PSSX)=" "
 S PSSX=PSSX+1
 Q
