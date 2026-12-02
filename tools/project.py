from pathlib import Path
import json,plistlib,uuid,shutil
r=Path(__file__).resolve().parents[1]
def pl(n,x):
 (r/n).write_bytes(plistlib.dumps(x,sort_keys=False))
base={'CFBundleDevelopmentRegion':'en','CFBundleDisplayName':'Uni Calbet','CFBundleExecutable':'$(EXECUTABLE_NAME)','CFBundleIdentifier':'$(PRODUCT_BUNDLE_IDENTIFIER)','CFBundleInfoDictionaryVersion':'6.0','CFBundleName':'$(PRODUCT_NAME)','CFBundlePackageType':'APPL','CFBundleShortVersionString':'$(MARKETING_VERSION)','CFBundleVersion':'$(CURRENT_PROJECT_VERSION)','LSRequiresIPhoneOS':True,'UILaunchScreen':{},'UIApplicationSupportsIndirectInputEvents':True,'UIBackgroundModes':['remote-notification'],'UISupportedInterfaceOrientations':['UIInterfaceOrientationPortrait','UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight'],'UISupportedInterfaceOrientations~ipad':['UIInterfaceOrientationPortrait','UIInterfaceOrientationPortraitUpsideDown','UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight'],'CFBundleURLTypes':[{'CFBundleURLName':'Learning paths','CFBundleURLSchemes':['astercourse']}],'ITSAppUsesNonExemptEncryption':False}
pl('Support/Study-Info.plist',base)
pl('Support/Card-Info.plist',{'CFBundleDisplayName':'Uni Calbet','CFBundleExecutable':'$(EXECUTABLE_NAME)','CFBundleIdentifier':'$(PRODUCT_BUNDLE_IDENTIFIER)','CFBundleInfoDictionaryVersion':'6.0','CFBundleName':'$(PRODUCT_NAME)','CFBundlePackageType':'XPC!','CFBundleShortVersionString':'$(MARKETING_VERSION)','CFBundleVersion':'$(CURRENT_PROJECT_VERSION)','NSExtension':{'NSExtensionPointIdentifier':'com.apple.widgetkit-extension'}})
pl('Support/Study.entitlements',{'com.apple.security.application-groups':['group.com.analyticsschool.app'],'com.apple.developer.icloud-container-identifiers':['iCloud.com.analyticsschool.app'],'com.apple.developer.icloud-services':['CloudKit'],'aps-environment':'development'})
pl('Support/Card.entitlements',{'com.apple.security.application-groups':['group.com.analyticsschool.app']})
pl('Support/PrivacyInfo.xcprivacy',{'NSPrivacyTracking':False,'NSPrivacyTrackingDomains':[],'NSPrivacyCollectedDataTypes':[],'NSPrivacyAccessedAPITypes':[{'NSPrivacyAccessedAPIType':'NSPrivacyAccessedAPICategoryUserDefaults','NSPrivacyAccessedAPITypeReasons':['CA92.1','1C8F.1']}]})
assets=r/'Aster'/'Marks.xcassets';icon=assets/'AcademyMark.appiconset';icon.mkdir(parents=True,exist_ok=True)
shutil.copy(r/'Artifacts'/'Icon.png',icon/'AcademyMark.png')
(assets/'Contents.json').write_text(json.dumps({'info':{'author':'xcode','version':1}}))
(icon/'Contents.json').write_text(json.dumps({'images':[{'filename':'AcademyMark.png','idiom':'universal','platform':'ios','size':'1024x1024'}],'info':{'author':'xcode','version':1}}))
o={}
def add(isa,**kw):
 i=uuid.uuid4().hex[:24].upper();o[i]=dict(isa=isa,**kw);return i
def file(path,kind):return add('PBXFileReference',lastKnownFileType=kind,path=path,sourceTree='<group>')
def bf(f,**kw):return add('PBXBuildFile',fileRef=f,**kw)
def group(name,children,path=None):return add('PBXGroup',children=children,name=name,**({'path':path} if path else {}),sourceTree='<group>')
files={n:file(n,'sourcecode.swift') for n in ['FolioNacre7.swift','LedgerSedge9.swift','AtriumVellum3.swift','ProofCairn6.swift']}
variant=[]
for name in ['academy.json','Localizable.strings']:
 children=[add('PBXFileReference',lastKnownFileType='text.json' if name.endswith('json') else 'text.plist.strings',name=l,path=f'{l}.lproj/{name}',sourceTree='<group>') for l in ['en','de','es','it','pt-BR','el']]
 variant.append(add('PBXVariantGroup',children=children,name=name,sourceTree='<group>'))
asset=file('Marks.xcassets','folder.assetcatalog')
appg=group('Aster',list(files.values())+variant+[asset],path='Aster')
wfile=file('LentilFacet8.swift','sourcecode.swift');wg=group('Cards',[wfile],path='Cards')
tfile=file('TraverseQuill4.swift','sourcecode.swift');tg=group('Checks',[tfile],path='Checks')
support={n:file(n,'text.plist.xml' if not n.endswith('xcstrings') else 'text.json.xcstrings') for n in ['Study-Info.plist','Card-Info.plist','Study.entitlements','Card.entitlements','PrivacyInfo.xcprivacy','InfoPlist.xcstrings']}
sg=group('Support',list(support.values()),path='Support')
prods=[add('PBXFileReference',explicitFileType=t,path=n,sourceTree='BUILT_PRODUCTS_DIR') for t,n in [('wrapper.application','AsterCourse.app'),('wrapper.app-extension','AsterCards.appex'),('wrapper.cfbundle','AsterChecks.xctest')]]
pg=group('Products',prods)
main=group('Academy',[appg,wg,tg,sg,pg])
def phase(isa,refs):return add(isa,buildActionMask=2147483647,files=[bf(i) for i in refs],runOnlyForDeploymentPostprocessing=0)
project=uuid.uuid4().hex[:24].upper();app=uuid.uuid4().hex[:24].upper();wid=uuid.uuid4().hex[:24].upper();test=uuid.uuid4().hex[:24].upper()
def dep(target):
 proxy=add('PBXContainerItemProxy',containerPortal=project,proxyType=1,remoteGlobalIDString=target,remoteInfo='Aster')
 return add('PBXTargetDependency',target=target,targetProxy=proxy)
def configs(values):
 children=[]
 for name in ['Debug','Release']:
  b=values.copy();b.update({'SWIFT_OPTIMIZATION_LEVEL':'-Onone' if name=='Debug' else '-O','DEBUG_INFORMATION_FORMAT':'dwarf' if name=='Debug' else 'dwarf-with-dsym'})
  children.append(add('XCBuildConfiguration',buildSettings=b,name=name))
 return add('XCConfigurationList',buildConfigurations=children,defaultConfigurationIsVisible=0,defaultConfigurationName='Release')
common={'SDKROOT':'iphoneos','IPHONEOS_DEPLOYMENT_TARGET':'17.0','SWIFT_VERSION':'5.0','CLANG_ENABLE_MODULES':'YES','CLANG_ENABLE_OBJC_ARC':'YES','ENABLE_USER_SCRIPT_SANDBOXING':'YES','SWIFT_STRICT_CONCURRENCY':'targeted','GCC_C_LANGUAGE_STANDARD':'gnu17','GCC_WARN_UNUSED_VARIABLE':'YES','ENABLE_TESTABILITY':'YES','SWIFT_ACTIVE_COMPILATION_CONDITIONS':'$(inherited) DEBUG'}
pconf=configs(common)
def tc(bundle,info,ent=None,**extra):
 b={'PRODUCT_BUNDLE_IDENTIFIER':bundle,'PRODUCT_NAME':'$(TARGET_NAME)','TARGETED_DEVICE_FAMILY':'1,2','MARKETING_VERSION':'1.3.0','CURRENT_PROJECT_VERSION':'1647','GENERATE_INFOPLIST_FILE':'YES','CODE_SIGN_STYLE':'Automatic','SUPPORTED_PLATFORMS':'iphoneos iphonesimulator','SUPPORTS_MACCATALYST':'NO','SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD':'NO','SWIFT_EMIT_LOC_STRINGS':'YES','LD_RUNPATH_SEARCH_PATHS':['$(inherited)','@executable_path/Frameworks'],'INFOPLIST_KEY_UIApplicationSceneManifest_Generation':'YES'}
 if info:b.update(INFOPLIST_FILE=info)
 if ent:b.update(CODE_SIGN_ENTITLEMENTS=ent)
 b.update(extra);return configs(b)
resources=variant+[support['InfoPlist.xcstrings'],support['PrivacyInfo.xcprivacy']]
embed=add('PBXCopyFilesBuildPhase',buildActionMask=2147483647,dstPath='',dstSubfolderSpec=13,files=[bf(prods[1],settings={'ATTRIBUTES':['RemoveHeadersOnCopy']})],name='Embed Learning Cards',runOnlyForDeploymentPostprocessing=0)
o[app]={'isa':'PBXNativeTarget','name':'AsterCourse','productName':'AsterCourse','productReference':prods[0],'productType':'com.apple.product-type.application','buildConfigurationList':tc('com.analyticsschool.app','Support/Study-Info.plist','Support/Study.entitlements',ASSETCATALOG_COMPILER_APPICON_NAME='AcademyMark'),'buildPhases':[phase('PBXSourcesBuildPhase',list(files.values())+[wfile]),phase('PBXFrameworksBuildPhase',[]),phase('PBXResourcesBuildPhase',resources+[asset]),embed],'dependencies':[dep(wid)],'buildRules':[]}
o[wid]={'isa':'PBXNativeTarget','name':'AsterCards','productName':'AsterCards','productReference':prods[1],'productType':'com.apple.product-type.app-extension','buildConfigurationList':tc('com.analyticsschool.app.cards','Support/Card-Info.plist','Support/Card.entitlements',APPLICATION_EXTENSION_API_ONLY='YES',SKIP_INSTALL='YES',SWIFT_ACTIVE_COMPILATION_CONDITIONS='$(inherited) ASTER_WIDGET',LD_RUNPATH_SEARCH_PATHS=['$(inherited)','@executable_path/../../Frameworks']),'buildPhases':[phase('PBXSourcesBuildPhase',[files['FolioNacre7.swift'],wfile]),phase('PBXFrameworksBuildPhase',[]),phase('PBXResourcesBuildPhase',resources)],'dependencies':[],'buildRules':[]}
o[test]={'isa':'PBXNativeTarget','name':'AsterChecks','productName':'AsterChecks','productReference':prods[2],'productType':'com.apple.product-type.bundle.ui-testing','buildConfigurationList':tc('com.analyticsschool.app.checks',None,TEST_TARGET_NAME='AsterCourse'),'buildPhases':[phase('PBXSourcesBuildPhase',[tfile]),phase('PBXFrameworksBuildPhase',[]),phase('PBXResourcesBuildPhase',[])],'dependencies':[dep(app)],'buildRules':[]}
o[project]={'isa':'PBXProject','attributes':{'BuildIndependentTargetsInParallel':'YES','LastUpgradeCheck':'2720','ORGANIZATIONNAME':'Aster Haven Learning','TargetAttributes':{app:{'CreatedOnToolsVersion':'27.2','SystemCapabilities':{'com.apple.ApplicationGroups.iOS':{'enabled':1},'com.apple.iCloud':{'enabled':1},'com.apple.Push':{'enabled':1}}},wid:{'CreatedOnToolsVersion':'27.2','SystemCapabilities':{'com.apple.ApplicationGroups.iOS':{'enabled':1}}},test:{'CreatedOnToolsVersion':'27.2','TestTargetID':app}}},'buildConfigurationList':pconf,'compatibilityVersion':'Xcode 15.0','developmentRegion':'en','hasScannedForEncodings':0,'knownRegions':['en','de','es','it','pt-BR','el','Base'],'mainGroup':main,'productRefGroup':pg,'projectDirPath':'','projectRoot':'','targets':[app,wid,test]}
def fmt(v,n=0):
 if isinstance(v,dict):return '{\n'+''.join('\t'*(n+1)+json.dumps(str(k))+' = '+fmt(x,n+1)+';\n' for k,x in v.items())+'\t'*n+'}'
 if isinstance(v,list):return '( '+', '.join(fmt(x,n+1) for x in v)+' )'
 return str(v) if isinstance(v,int) else json.dumps(v,ensure_ascii=False)
p=r/'AnalyticsSchool.xcodeproj';(p/'xcshareddata'/'xcschemes').mkdir(parents=True,exist_ok=True)
(p/'project.pbxproj').write_text('// !$*UTF8*$!\n'+fmt({'archiveVersion':1,'classes':{},'objectVersion':60,'objects':o,'rootObject':project})+'\n')
def ref(id,name):return f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{id}" BuildableName="{name}" BlueprintName="{name.split(chr(46))[0]}" ReferencedContainer="container:AnalyticsSchool.xcodeproj"/>'
scheme=f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="2720" version="1.7"><BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries><BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">{ref(app,'AsterCourse.app')}</BuildActionEntry></BuildActionEntries></BuildAction><TestAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv="YES"><Testables><TestableReference skipped="NO">{ref(test,'AsterChecks.xctest')}</TestableReference></Testables></TestAction><LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB" launchStyle="0" useCustomWorkingDirectory="NO" ignoresPersistentStateOnLaunch="NO" debugDocumentVersioning="YES" debugServiceExtension="internal" allowLocationSimulation="NO"><BuildableProductRunnable runnableDebuggingMode="0">{ref(app,'AsterCourse.app')}</BuildableProductRunnable></LaunchAction><ProfileAction buildConfiguration="Release" shouldUseLaunchSchemeArgsEnv="YES" savedToolIdentifier="" useCustomWorkingDirectory="NO" debugDocumentVersioning="YES"><BuildableProductRunnable runnableDebuggingMode="0">{ref(app,'AsterCourse.app')}</BuildableProductRunnable></ProfileAction><AnalyzeAction buildConfiguration="Debug"/><ArchiveAction buildConfiguration="Release" revealArchiveInOrganizer="YES"/></Scheme>'''
(p/'xcshareddata'/'xcschemes'/'AsterCourse.xcscheme').write_text(scheme)
print('Project created;',len(o),'unique objects')
