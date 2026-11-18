SDES955P ;ALB/RN - SD*5.3*955 Post Init Routine ; Sep 27, 2026
 ;;5.3;SCHEDULING;**955 **;AUG 13, 1993;Build 7
 ;;Per VHA Directive 6402, this routine should not be modified
 ;
 Q
 ;
POST ; Post-Installation Entry Point
 ;
 D NEWRPCS
 D FIX950
 Q
 ;
NEWRPCS ; Post-Installation Process for adding new RPCs to SDESRPC context
 N ADDERROR,ERRORS,OPTIONIEN,RPCNAME,RPCTEXT
 ;
 ; Retrieve IEN for SDESRPC Option
 ;
 S OPTIONIEN=$O(^DIC(19,"B","SDESRPC",0))
 I 'OPTIONIEN D  Q
 . D MES^XPDUTL("")
 . D MES^XPDUTL("** There has been an issue identifying the SDESRPC Option.")
 . D MES^XPDUTL("      This patch may need to be re-installed at a later time.")
 ;
 ;;; Update OPTION (#19) file
 ;
 D MES^XPDUTL("")
 D MES^XPDUTL(">>> Updating the SDESRPC option.")
 D MES^XPDUTL("")
 ;
 ; Attempt to add new RPC(s) to SDESRPC option
 ;
 S (ADDERROR,ERRORS)=0
 F RPCTEXT=1:1 S RPCNAME=$P($T(ADD+RPCTEXT),";;",2) Q:RPCNAME="QUIT"  D
 . D ADDRPC(.ADDERROR,OPTIONIEN,RPCNAME)
 . I ADDERROR S ERRORS=1
 ;
 I ERRORS D  Q
 . D MES^XPDUTL("")
 . D MES^XPDUTL("        *** The issues referenced above need to be addressed. ***")
 ;
 D MES^XPDUTL("")
 D MES^XPDUTL(">>> Updates to the SDESRPC have completed successfully. <<<")
 ;
 Q
 ;
ADDRPC(ADDERROR,OPTIONIEN,RPCNAME) ;Add RPC(s) to the SDESRPC Option
 N FDA,FDAERR,RPCIEN
 S ADDERROR=0
 ;
 ; Verify that the RPC is valid
 ;
 I '$D(^XWB(8994,"B",RPCNAME)) D  Q
 . S ADDERROR=1
 . D MES^XPDUTL("")
 . D MES^XPDUTL("** RPC "_RPCNAME_" does not exist in file #8994 and cannot be added")
 . D MES^XPDUTL("      to the SDESRPC Option.")
 ;
 S RPCIEN=$O(^XWB(8994,"B",RPCNAME,0))
 I 'RPCIEN D  Q
 . S ADDERROR=1
 . D MES^XPDUTL("")
 . D MES^XPDUTL("** There has been an issue identifying the "_RPCNAME_" RPC.")
 . D MES^XPDUTL("      This patch may need to be re-installed at a later time.")
 ;
 ; Attempt to register the RPC to the SDESRPC context
 ;
 I $D(^DIC(19,OPTIONIEN,"RPC","B",RPCIEN)) D  Q
 . D MES^XPDUTL("")
 . D MES^XPDUTL("** RPC "_RPCNAME_" is already registered to SDESRPC.")
 ;
 S ADDERROR=0
 S FDA(19.05,"+1,"_OPTIONIEN_",",.01)=RPCIEN
 D UPDATE^DIE(,"FDA",,"FDAERR") K FDA
 ;
 I $D(FDAERR) D  Q
 . S ADDERROR=1
 . D MES^XPDUTL("")
 . D MES^XPDUTL("** There was an issue adding RPC "_RPCNAME_" to the")
 . D MES^XPDUTL("     SDESRPC context. It may need to be added manually.")
 . D MES^XPDUTL("     Additional Error Text: "_$G(FDAERR("DIERR",1,"PARAM","IENS")))
 . D MES^XPDUTL("       "_$G(FDAERR("DIERR",1,"TEXT",1))_".")
 ;
 D MES^XPDUTL("")
 D MES^XPDUTL(">> RPC "_RPCNAME_" has been successfully registered to SDESRPC.")
 Q
 ;
ADD ; codes to added to SDESRPC context - ;;rpc name
 ;;SDES2 DELETE CLINIC GROUP
 ;;QUIT
 ;
FIX950 ;
 D MES^XPDUTL("")
 D MES^XPDUTL(" Reverse SD*5.3*950 data changes to clinics' self-scheduling configurations.")
 D MES^XPDUTL("")
 D MES^XPDUTL("")
 N ZTDESC,ZTRTN,ZTIO,ZTSK,X,ZTDTH,ZTSAVE
 S ZTDESC="SD*5.3*955 Post Install Routine - FIX950"
 D NOW^%DTC
 S ZTDTH=$P($H,",",1)_","_86399,ZTIO="",ZTRTN="FIX950PROCESS^SDES955P",ZTSAVE("*")=""
 D ^%ZTLOAD
 I $D(ZTSK) D  Q
 . D MES^XPDUTL(" >>>Task "_ZTSK_" has been queued.")
 . D MES^XPDUTL("")
 I '$D(ZTSK) D
 . D MES^XPDUTL(" UNABLE TO QUEUE THIS JOB.")
 . D MES^XPDUTL(" Please contact the National Help Desk to report this issue.")
 Q
 ;
FIX950PROCESS ;
 N I,CLINICIEN,SITENUMBER,PROD
 S SITENUMBER=+$$STA^XUAF4($$KSP^XUPARAM("INST"))
 S PROD=$$PROD^XUPROD
 ;
 ; For Salt Lake City - Site 660
 I SITENUMBER=660 D
 . D FIX950INIT
 . F I=1:1 S CLINICIEN=$P($T(SITE660+I),";",2) Q:CLINICIEN="QUIT"  D DATAFIX(+CLINICIEN)
 ;
 ; For San Diego - Site 664
 I SITENUMBER=664 D
 . D FIX950INIT
 . F I=1:1 S CLINICIEN=$P($T(SITE664+I),";",2) Q:CLINICIEN="QUIT"  D DATAFIX(+CLINICIEN)
 ;
 ; For Dev/Chy0016 testing
 I SITENUMBER=442,'PROD D
 . D FIX950INIT
 . F I=1:1 S CLINICIEN=$P($T(SITE442+I),";",2) Q:CLINICIEN="QUIT"  D DATAFIX(+CLINICIEN)
 ;
 ; For SQA/Chy0025 testing
 I SITENUMBER=902,'PROD D
 . D FIX950INIT
 . F I=1:1 S CLINICIEN=$P($T(SITE902+I),";",2) Q:CLINICIEN="QUIT"  D DATAFIX(+CLINICIEN)
 ;
 ; For SQA/Chy0124 testing
 I SITENUMBER=958,'PROD D
 . D FIX950INIT
 . F I=1:1 S CLINICIEN=$P($T(SITE958+I),";",2) Q:CLINICIEN="QUIT"  D DATAFIX(+CLINICIEN)
 ;
 K ^XTMP("SDES955P-950FIX","COUNT") ;Clean up for the reporting
 D FIX950MAIL
 ;
 Q
 ;
FIX950INIT ;
 K ^XTMP("SDES955P-950FIX")
 S ^XTMP("SDES955P-950FIX",0)=$$FMADD^XLFDT(DT,30)_"^"_DT_"^SD*5.3*955"
 S ^XTMP("SDES955P-950FIX",1)="**********************************FIX FOR 950P********************************"
 S ^XTMP("SDES955P-950FIX",2)=""
 S ^XTMP("SDES955P-950FIX","COUNT")=2
 ;
 Q
 ;
DATAFIX(CLINICIEN) ;
 N ERRORS,FDA,COUNT
 S ^XTMP("SDES955P-950FIX","COUNT")=^XTMP("SDES955P-950FIX","COUNT")+1
 S COUNT=+$G(^XTMP("SDES955P-950FIX","COUNT"))
 I '$D(^SC(CLINICIEN,0)) S ^XTMP("SDES955P-950FIX",COUNT)="Clinic: "_CLINICIEN_" - NOT DEFINED - Not Updated" Q
 ;
 S FDA(44,CLINICIEN_",",61)="N"
 D FILE^DIE(,"FDA","ERRORS")
 ;
 I $D(ERRORS) D  Q
 . S ^XTMP("SDES955P-950FIX",COUNT)="Clinic: "_CLINICIEN_" - NOT DEFINED - Not Updated"
 ;
 S ^XTMP("SDES955P-950FIX",COUNT)="Clinic: "_CLINICIEN_" - Successfully Updated"
 Q
 ;
 ;
FIX950MAIL ;
 N SITENUMBER,MESS1,XMTEXT,XMSUB,XMY,XMDUZ,DIFROM,%,D,D0,D1,D2,DG,DIC,DICR,DIW,XMDUN,XMZ,PROD
 S SITENUMBER=+$$STA^XUAF4($$KSP^XUPARAM("INST"))
 S PROD=$$PROD^XUPROD
 S MESS1="Station: "_SITENUMBER_" ("_$S(PROD:"PROD",1:"TEST")_") - "
 S XMDUZ=DUZ
 S XMTEXT="^XTMP(""SDES955P-950FIX"","
 S XMSUB=MESS1_"SD*5.3*955 Post Install Routine - FIX950"
 S XMDUZ=.5,XMY(DUZ)="",XMY(XMDUZ)=""
 S XMY("CROSSETT.JAMES@FORUM.DOMAIN.EXT")=""
 S XMY("BARBER.LORI@FORUM.DOMAIN.EXT")=""
 S XMY("BUTLER.BRANDON@FORUM.DOMAIN.EXT")=""
 S XMY("SWESKY.JEFFREY@FORUM.DOMAIN.EXT")=""
 I PROD D
 . S XMY("DUNNAM.DAVID@FORUM.DOMAIN.EXT")=""
 . S XMY("CRUZ.ORLANDO@FORUM.DOMAIN.EXT")=""
 D ^XMD
 Q
 ;
SITE660 ; Salt Lake City
 ;16894
 ;20590
 ;19799
 ;17472
 ;17779
 ;19277
 ;17736
 ;18608
 ;14042
 ;22083
 ;16641
 ;11027
 ;15360
 ;20784
 ;14314
 ;16197
 ;22169
 ;8720
 ;9467
 ;17834
 ;11315
 ;19651
 ;15572
 ;21136
 ;16199
 ;22357
 ;20632
 ;15172
 ;20010
 ;22543
 ;18885
 ;22373
 ;11316
 ;20742
 ;16114
 ;20737
 ;19068
 ;19653
 ;22080
 ;22824
 ;QUIT
 ;
SITE664 ; San Diego
 ;22361
 ;12045
 ;22346
 ;22362
 ;7709
 ;12346
 ;7539
 ;21393
 ;20950
 ;20955
 ;14632
 ;20397
 ;20398
 ;18917
 ;18913
 ;21384
 ;18865
 ;22407
 ;QUIT
 ;
SITE442 ; Chy0016
 ;5643
 ;5644
 ;5645
 ;5745
 ;5746
 ;5939
 ;5963
 ;5987
 ;5991
 ;6000
 ;6012
 ;6107
 ;999999
 ;QUIT
 ;
SITE902 ; Chy0025
 ;5124
 ;5203
 ;5400
 ;QUIT
 ;
SITE958 ; Chy0124
 ;6227
 ;7372
 ;8758
 ;QUIT
 ;
