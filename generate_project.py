import os
import hashlib

def make_uuid(seed):
    """Generates a stable, unique 24-character hexadecimal string for Xcode UUIDs."""
    h = hashlib.sha1(seed.encode('utf-8')).hexdigest()
    return f"ADDB74E0{h[:16]}".upper()

def main():
    print("Generating NadiShuddhi.xcodeproj...")
    
    # 1. List all source files and assets programmatically
    app_sources = [
        "NadiShuddhi/App/NadiShuddhiApp.swift",
        "NadiShuddhi/Models/BreathingPattern.swift",
        "NadiShuddhi/Models/PracticeSession.swift",
        "NadiShuddhi/Models/UserPreferences.swift",
        "NadiShuddhi/Models/BreathingCapacity.swift",
        "NadiShuddhi/Services/BreathingEngine.swift",
        "NadiShuddhi/Services/AudioManager.swift",
        "NadiShuddhi/Services/HapticManager.swift",
        "NadiShuddhi/Services/NotificationManager.swift",
        "NadiShuddhi/Services/SessionRepository.swift",
        "NadiShuddhi/ViewModels/HomeViewModel.swift",
        "NadiShuddhi/ViewModels/PracticeViewModel.swift",
        "NadiShuddhi/ViewModels/StatisticsViewModel.swift",
        "NadiShuddhi/ViewModels/SettingsViewModel.swift",
        "NadiShuddhi/Views/WelcomeView.swift",
        "NadiShuddhi/Views/HomeView.swift",
        "NadiShuddhi/Views/PracticeView.swift",
        "NadiShuddhi/Views/StatisticsView.swift",
        "NadiShuddhi/Views/SettingsView.swift",
        "NadiShuddhi/Views/CapacityTestView.swift",
        "NadiShuddhi/Views/Components/LotusLogo.swift",
        "NadiShuddhi/Views/Components/BreathingRing.swift",
        "NadiShuddhi/Views/Components/CircularProgress.swift",
        "NadiShuddhi/Views/Components/StatCard.swift",
        "NadiShuddhi/Views/Components/SessionRow.swift",
        "NadiShuddhi/Views/Components/ThemeModifier.swift",
        "NadiShuddhi/Views/Components/DesignSystem.swift",
    ]
    
    test_sources = [
        "NadiShuddhiTests/BreathingEngineTests.swift",
        "NadiShuddhiTests/SequenceTests.swift",
        "NadiShuddhiTests/SessionRepositoryTests.swift",
        "NadiShuddhiTests/CapacityTests.swift",
    ]
    
    resources = [
        "NadiShuddhi/Assets.xcassets"
    ]
    
    # Ensure parent directories for xcodeproj exist
    os.makedirs("NadiShuddhi.xcodeproj", exist_ok=True)
    
    # Generate UUIDs
    # Groups
    g_main_id = make_uuid("group_main")
    g_app_id = make_uuid("group_app")
    g_models_id = make_uuid("group_models")
    g_services_id = make_uuid("group_services")
    g_viewmodels_id = make_uuid("group_viewmodels")
    g_views_id = make_uuid("group_views")
    g_components_id = make_uuid("group_components")
    g_tests_id = make_uuid("group_tests")
    g_products_id = make_uuid("group_products")
    g_frameworks_id = make_uuid("group_frameworks")
    
    # Products
    p_app_id = make_uuid("product_app")
    p_tests_id = make_uuid("product_tests")
    
    # Targets
    t_app_id = make_uuid("target_app")
    t_tests_id = make_uuid("target_tests")
    
    # Build Phases
    bp_app_sources_id = make_uuid("buildphase_app_sources")
    bp_app_frameworks_id = make_uuid("buildphase_app_frameworks")
    bp_app_resources_id = make_uuid("buildphase_app_resources")
    
    bp_tests_sources_id = make_uuid("buildphase_tests_sources")
    bp_tests_frameworks_id = make_uuid("buildphase_tests_frameworks")
    bp_tests_resources_id = make_uuid("buildphase_tests_resources")
    
    # Target Dependency (Tests depend on App)
    dep_id = make_uuid("target_dependency")
    dep_proxy_id = make_uuid("target_dependency_proxy")
    
    # Build Configurations
    bc_app_debug_id = make_uuid("buildconfig_app_debug")
    bc_app_release_id = make_uuid("buildconfig_app_release")
    bc_tests_debug_id = make_uuid("buildconfig_tests_debug")
    bc_tests_release_id = make_uuid("buildconfig_tests_release")
    bc_proj_debug_id = make_uuid("buildconfig_proj_debug")
    bc_proj_release_id = make_uuid("buildconfig_proj_release")
    
    # Configuration Lists
    cl_app_id = make_uuid("configlist_app")
    cl_tests_id = make_uuid("configlist_tests")
    cl_proj_id = make_uuid("configlist_proj")
    
    # Project
    proj_id = make_uuid("project")
    
    # Build Files & File References Maps
    build_files = []
    file_refs = []
    
    app_sources_build_lines = []
    tests_sources_build_lines = []
    resources_build_lines = []
    
    # Add App Sources
    for filepath in app_sources:
        filename = os.path.basename(filepath)
        f_ref = make_uuid(f"fileref_{filepath}")
        b_ref = make_uuid(f"buildfile_{filepath}")
        
        file_refs.append(f'\t\t{f_ref} /* {filename} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = "{filename}"; path = "{filepath}"; sourceTree = "<group>"; }};')
        build_files.append(f'\t\t{b_ref} /* {filename} in Sources */ = {{isa = PBXBuildFile; fileRef = {f_ref} /* {filename} */; }};')
        app_sources_build_lines.append(f'\t\t\t{b_ref} /* {filename} in Sources */,')
        
    # Add Test Sources
    for filepath in test_sources:
        filename = os.path.basename(filepath)
        f_ref = make_uuid(f"fileref_{filepath}")
        b_ref = make_uuid(f"buildfile_{filepath}")
        
        file_refs.append(f'\t\t{f_ref} /* {filename} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = "{filename}"; path = "{filepath}"; sourceTree = "<group>"; }};')
        build_files.append(f'\t\t{b_ref} /* {filename} in Sources */ = {{isa = PBXBuildFile; fileRef = {f_ref} /* {filename} */; }};')
        tests_sources_build_lines.append(f'\t\t\t{b_ref} /* {filename} in Sources */,')
        
    # Add Resources
    for filepath in resources:
        filename = os.path.basename(filepath)
        f_ref = make_uuid(f"fileref_{filepath}")
        b_ref = make_uuid(f"buildfile_{filepath}")
        
        file_refs.append(f'\t\t{f_ref} /* {filename} */ = {{isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; name = "{filename}"; path = "{filepath}"; sourceTree = "<group>"; }};')
        build_files.append(f'\t\t{b_ref} /* {filename} in Resources */ = {{isa = PBXBuildFile; fileRef = {f_ref} /* {filename} */; }};')
        resources_build_lines.append(f'\t\t\t{b_ref} /* {filename} in Resources */,')

    # Add Target Products
    file_refs.append(f'\t\t{p_app_id} /* NadiShuddhi.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = "NadiShuddhi.app"; sourceTree = BUILT_PRODUCTS_DIR; }};')
    file_refs.append(f'\t\t{p_tests_id} /* NadiShuddhiTests.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = "NadiShuddhiTests.xctest"; sourceTree = BUILT_PRODUCTS_DIR; }};')

    # Write pbxproj
    with open("NadiShuddhi.xcodeproj/project.pbxproj", "w") as f:
        f.write('// !$*UTF8*$!\n')
        f.write('{\n')
        f.write('\tarchiveVersion = 1;\n')
        f.write('\tclasses = {\n')
        f.write('\t};\n')
        f.write('\tobjectVersion = 56;\n')
        f.write('\tobjects = {\n\n')
        
        # --- PBXBuildFile Section ---
        f.write('/* Begin PBXBuildFile section */\n')
        for line in build_files:
            f.write(line + "\n")
        f.write('/* End PBXBuildFile section */\n\n')
        
        # --- PBXContainerItemProxy Section ---
        f.write('/* Begin PBXContainerItemProxy section */\n')
        f.write(f'\t\t{dep_proxy_id} /* PBXContainerItemProxy */ = {{\n')
        f.write('\t\t\tisa = PBXContainerItemProxy;\n')
        f.write(f'\t\t\tcontainerPortal = {proj_id} /* Project object */;\n')
        f.write('\t\t\tproxyType = 1;\n')
        f.write(f'\t\t\tremoteGlobalIDString = {t_app_id};\n')
        f.write('\t\t\tremoteInfo = NadiShuddhi;\n')
        f.write('\t\t};\n')
        f.write('/* End PBXContainerItemProxy section */\n\n')
        
        # --- PBXFileReference Section ---
        f.write('/* Begin PBXFileReference section */\n')
        for line in file_refs:
            f.write(line + "\n")
        f.write('/* End PBXFileReference section */\n\n')
        
        # --- PBXFrameworksBuildPhase Section ---
        f.write('/* Begin PBXFrameworksBuildPhase section */\n')
        f.write(f'\t\t{bp_app_frameworks_id} /* Frameworks */ = {{\n')
        f.write('\t\t\tisa = PBXFrameworksBuildPhase;\n')
        f.write('\t\t\tbuildActionMask = 2147483647;\n')
        f.write('\t\t\tfiles = (\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\trunOnlyForDeploymentPostprocessing = 0;\n')
        f.write('\t\t};\n')
        
        f.write(f'\t\t{bp_tests_frameworks_id} /* Frameworks */ = {{\n')
        f.write('\t\t\tisa = PBXFrameworksBuildPhase;\n')
        f.write('\t\t\tbuildActionMask = 2147483647;\n')
        f.write('\t\t\tfiles = (\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\trunOnlyForDeploymentPostprocessing = 0;\n')
        f.write('\t\t};\n')
        f.write('/* End PBXFrameworksBuildPhase section */\n\n')
        
        # --- PBXGroup Section ---
        f.write('/* Begin PBXGroup section */\n')
        
        # Main Group
        f.write(f'\t\t{g_main_id} = {{\n')
        f.write('\t\t\tisa = PBXGroup;\n')
        f.write('\t\t\tchildren = (\n')
        f.write(f'\t\t\t\t{g_app_id} /* NadiShuddhi */,\n')
        f.write(f'\t\t\t\t{g_tests_id} /* NadiShuddhiTests */,\n')
        f.write(f'\t\t\t\t{g_frameworks_id} /* Frameworks */,\n')
        f.write(f'\t\t\t\t{g_products_id} /* Products */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tsourceTree = "<group>";\n')
        f.write('\t\t};\n')
        
        # Products Group
        f.write(f'\t\t{g_products_id} /* Products */ = {{\n')
        f.write('\t\t\tisa = PBXGroup;\n')
        f.write('\t\t\tchildren = (\n')
        f.write(f'\t\t\t\t{p_app_id} /* NadiShuddhi.app */,\n')
        f.write(f'\t\t\t\t{p_tests_id} /* NadiShuddhiTests.xctest */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tname = Products;\n')
        f.write('\t\t\tsourceTree = "<group>";\n')
        f.write('\t\t};\n')
        
        # Frameworks Group
        f.write(f'\t\t{g_frameworks_id} /* Frameworks */ = {{\n')
        f.write('\t\t\tisa = PBXGroup;\n')
        f.write('\t\t\tchildren = (\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tname = Frameworks;\n')
        f.write('\t\t\tsourceTree = "<group>";\n')
        f.write('\t\t};\n')
        
        # App Subgroups
        f.write(f'\t\t{g_app_id} /* NadiShuddhi */ = {{\n')
        f.write('\t\t\tisa = PBXGroup;\n')
        f.write('\t\t\tchildren = (\n')
        f.write(f'\t\t\t\t{g_models_id} /* Models */,\n')
        f.write(f'\t\t\t\t{g_services_id} /* Services */,\n')
        f.write(f'\t\t\t\t{g_viewmodels_id} /* ViewModels */,\n')
        f.write(f'\t\t\t\t{g_views_id} /* Views */,\n')
        # Subgroup individual files
        f.write(f'\t\t\t\t{make_uuid("fileref_NadiShuddhi/App/NadiShuddhiApp.swift")} /* NadiShuddhiApp.swift */,\n')
        f.write(f'\t\t\t\t{make_uuid("fileref_NadiShuddhi/Assets.xcassets")} /* Assets.xcassets */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tname = NadiShuddhi;\n')
        f.write('\t\t\tsourceTree = "<group>";\n')
        f.write('\t\t};\n')
        
        # Models Group
        f.write(f'\t\t{g_models_id} /* Models */ = {{\n')
        f.write('\t\t\tisa = PBXGroup;\n')
        f.write('\t\t\tchildren = (\n')
        for fpath in [x for x in app_sources if "NadiShuddhi/Models/" in x]:
            f.write(f'\t\t\t\t{make_uuid("fileref_" + fpath)} /* {os.path.basename(fpath)} */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tname = Models;\n')
        f.write('\t\t\tsourceTree = "<group>";\n')
        f.write('\t\t};\n')
        
        # Services Group
        f.write(f'\t\t{g_services_id} /* Services */ = {{\n')
        f.write('\t\t\tisa = PBXGroup;\n')
        f.write('\t\t\tchildren = (\n')
        for fpath in [x for x in app_sources if "NadiShuddhi/Services/" in x]:
            f.write(f'\t\t\t\t{make_uuid("fileref_" + fpath)} /* {os.path.basename(fpath)} */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tname = Services;\n')
        f.write('\t\t\tsourceTree = "<group>";\n')
        f.write('\t\t};\n')
        
        # ViewModels Group
        f.write(f'\t\t{g_viewmodels_id} /* ViewModels */ = {{\n')
        f.write('\t\t\tisa = PBXGroup;\n')
        f.write('\t\t\tchildren = (\n')
        for fpath in [x for x in app_sources if "NadiShuddhi/ViewModels/" in x]:
            f.write(f'\t\t\t\t{make_uuid("fileref_" + fpath)} /* {os.path.basename(fpath)} */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tname = ViewModels;\n')
        f.write('\t\t\tsourceTree = "<group>";\n')
        f.write('\t\t};\n')
        
        # Views Group
        f.write(f'\t\t{g_views_id} /* Views */ = {{\n')
        f.write('\t\t\tisa = PBXGroup;\n')
        f.write('\t\t\tchildren = (\n')
        f.write(f'\t\t\t\t{g_components_id} /* Components */,\n')
        for fpath in [x for x in app_sources if "NadiShuddhi/Views/" in x and "Components/" not in x]:
            f.write(f'\t\t\t\t{make_uuid("fileref_" + fpath)} /* {os.path.basename(fpath)} */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tname = Views;\n')
        f.write('\t\t\tsourceTree = "<group>";\n')
        f.write('\t\t};\n')
        
        # Components Group
        f.write(f'\t\t{g_components_id} /* Components */ = {{\n')
        f.write('\t\t\tisa = PBXGroup;\n')
        f.write('\t\t\tchildren = (\n')
        for fpath in [x for x in app_sources if "NadiShuddhi/Views/Components/" in x]:
            f.write(f'\t\t\t\t{make_uuid("fileref_" + fpath)} /* {os.path.basename(fpath)} */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tname = Components;\n')
        f.write('\t\t\tsourceTree = "<group>";\n')
        f.write('\t\t};\n')
        
        # Tests Group
        f.write(f'\t\t{g_tests_id} /* NadiShuddhiTests */ = {{\n')
        f.write('\t\t\tisa = PBXGroup;\n')
        f.write('\t\t\tchildren = (\n')
        for fpath in test_sources:
            f.write(f'\t\t\t\t{make_uuid("fileref_" + fpath)} /* {os.path.basename(fpath)} */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tname = NadiShuddhiTests;\n')
        f.write('\t\t\tsourceTree = "<group>";\n')
        f.write('\t\t};\n')
        
        f.write('/* End PBXGroup section */\n\n')
        
        # --- PBXNativeTarget Section ---
        f.write('/* Begin PBXNativeTarget section */\n')
        
        # App Target
        f.write(f'\t\t{t_app_id} /* NadiShuddhi */ = {{\n')
        f.write('\t\t\tisa = PBXNativeTarget;\n')
        f.write(f'\t\t\tbuildConfigurationList = {cl_app_id} /* Build configuration list for PBXNativeTarget "NadiShuddhi" */;\n')
        f.write('\t\t\tbuildPhases = (\n')
        f.write(f'\t\t\t\t{bp_app_sources_id} /* Sources */,\n')
        f.write(f'\t\t\t\t{bp_app_frameworks_id} /* Frameworks */,\n')
        f.write(f'\t\t\t\t{bp_app_resources_id} /* Resources */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tbuildRules = (\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tdependencies = (\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tname = NadiShuddhi;\n')
        f.write(f'\t\t\tproductName = NadiShuddhi;\n')
        f.write(f'\t\t\tproductReference = {p_app_id} /* NadiShuddhi.app */;\n')
        f.write('\t\t\tproductType = "com.apple.product-type.application";\n')
        f.write('\t\t};\n')
        
        # Tests Target
        f.write(f'\t\t{t_tests_id} /* NadiShuddhiTests */ = {{\n')
        f.write('\t\t\tisa = PBXNativeTarget;\n')
        f.write(f'\t\t\tbuildConfigurationList = {cl_tests_id} /* Build configuration list for PBXNativeTarget "NadiShuddhiTests" */;\n')
        f.write('\t\t\tbuildPhases = (\n')
        f.write(f'\t\t\t\t{bp_tests_sources_id} /* Sources */,\n')
        f.write(f'\t\t\t\t{bp_tests_frameworks_id} /* Frameworks */,\n')
        f.write(f'\t\t\t\t{bp_tests_resources_id} /* Resources */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tbuildRules = (\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tdependencies = (\n')
        f.write(f'\t\t\t\t{dep_id} /* PBXTargetDependency */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tname = NadiShuddhiTests;\n')
        f.write(f'\t\t\tproductName = NadiShuddhiTests;\n')
        f.write(f'\t\t\tproductReference = {p_tests_id} /* NadiShuddhiTests.xctest */;\n')
        f.write('\t\t\tproductType = "com.apple.product-type.bundle.unit-test";\n')
        f.write('\t\t};\n')
        
        f.write('/* End PBXNativeTarget section */\n\n')
        
        # --- PBXProject Section ---
        f.write('/* Begin PBXProject section */\n')
        f.write(f'\t\t{proj_id} /* Project object */ = {{\n')
        f.write('\t\t\tisa = PBXProject;\n')
        f.write('\t\t\tattributes = {\n')
        f.write('\t\t\t\tBuildIndependentTargetsInParallel = YES;\n')
        f.write('\t\t\t\tLastSwiftUpdateCheck = 1500;\n')
        f.write('\t\t\t\tLastUpgradeCheck = 1500;\n')
        f.write('\t\t\t\tTargetAttributes = {\n')
        f.write(f'\t\t\t\t\t{t_app_id} = {{\n')
        f.write('\t\t\t\t\t\tCreatedOnToolsVersion = 15.0;\n')
        f.write('\t\t\t\t\t\tDevelopmentTeam = "";\n')
        f.write('\t\t\t\t\t\tProvisioningStyle = Automatic;\n')
        f.write('\t\t\t\t\t};\n')
        f.write(f'\t\t\t\t\t{t_tests_id} = {{\n')
        f.write('\t\t\t\t\t\tCreatedOnToolsVersion = 15.0;\n')
        f.write(f'\t\t\t\t\t\tTestTargetID = {t_app_id};\n')
        f.write('\t\t\t\t\t};\n')
        f.write('\t\t\t\t};\n')
        f.write('\t\t\t};\n')
        f.write(f'\t\t\tbuildConfigurationList = {cl_proj_id} /* Build configuration list for PBXProject "NadiShuddhi" */;\n')
        f.write('\t\t\tcompatibilityVersion = "Xcode 14.0";\n')
        f.write('\t\t\tdevelopmentRegion = en;\n')
        f.write('\t\t\thasScannedForEncodings = 0;\n')
        f.write('\t\t\tknownRegions = (\n')
        f.write('\t\t\t\ten,\n')
        f.write('\t\t\t\tBase,\n')
        f.write('\t\t\t);\n')
        f.write(f'\t\t\tmainGroup = {g_main_id};\n')
        f.write(f'\t\t\tproductRefGroup = {g_products_id} /* Products */;\n')
        f.write('\t\t\tprojectDirPath = "";\n')
        f.write('\t\t\tprojectRoot = "";\n')
        f.write('\t\t\ttargets = (\n')
        f.write(f'\t\t\t\t{t_app_id} /* NadiShuddhi */,\n')
        f.write(f'\t\t\t\t{t_tests_id} /* NadiShuddhiTests */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t};\n')
        f.write('/* End PBXProject section */\n\n')
        
        # --- PBXResourcesBuildPhase Section ---
        f.write('/* Begin PBXResourcesBuildPhase section */\n')
        
        # App Resources Build Phase
        f.write(f'\t\t{bp_app_resources_id} /* Resources */ = {{\n')
        f.write('\t\t\tisa = PBXResourcesBuildPhase;\n')
        f.write('\t\t\tbuildActionMask = 2147483647;\n')
        f.write('\t\t\tfiles = (\n')
        for line in resources_build_lines:
            f.write(line + "\n")
        f.write('\t\t\t);\n')
        f.write('\t\t\trunOnlyForDeploymentPostprocessing = 0;\n')
        f.write('\t\t};\n')
        
        # Tests Resources Build Phase (Empty)
        f.write(f'\t\t{bp_tests_resources_id} /* Resources */ = {{\n')
        f.write('\t\t\tisa = PBXResourcesBuildPhase;\n')
        f.write('\t\t\tbuildActionMask = 2147483647;\n')
        f.write('\t\t\tfiles = (\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\trunOnlyForDeploymentPostprocessing = 0;\n')
        f.write('\t\t};\n')
        f.write('/* End PBXResourcesBuildPhase section */\n\n')
        
        # --- PBXSourcesBuildPhase Section ---
        f.write('/* Begin PBXSourcesBuildPhase section */\n')
        
        # App Sources Build Phase
        f.write(f'\t\t{bp_app_sources_id} /* Sources */ = {{\n')
        f.write('\t\t\tisa = PBXSourcesBuildPhase;\n')
        f.write('\t\t\tbuildActionMask = 2147483647;\n')
        f.write('\t\t\tfiles = (\n')
        for line in app_sources_build_lines:
            f.write(line + "\n")
        f.write('\t\t\t);\n')
        f.write('\t\t\trunOnlyForDeploymentPostprocessing = 0;\n')
        f.write('\t\t};\n')
        
        # Tests Sources Build Phase
        f.write(f'\t\t{bp_tests_sources_id} /* Sources */ = {{\n')
        f.write('\t\t\tisa = PBXSourcesBuildPhase;\n')
        f.write('\t\t\tbuildActionMask = 2147483647;\n')
        f.write('\t\t\tfiles = (\n')
        for line in tests_sources_build_lines:
            f.write(line + "\n")
        f.write('\t\t\t);\n')
        f.write('\t\t\trunOnlyForDeploymentPostprocessing = 0;\n')
        f.write('\t\t};\n')
        f.write('/* End PBXSourcesBuildPhase section */\n\n')
        
        # --- PBXTargetDependency Section ---
        f.write('/* Begin PBXTargetDependency section */\n')
        f.write(f'\t\t{dep_id} /* PBXTargetDependency */ = {{\n')
        f.write('\t\t\tisa = PBXTargetDependency;\n')
        f.write(f'\t\t\ttarget = {t_app_id} /* NadiShuddhi */;\n')
        f.write(f'\t\t\ttargetProxy = {dep_proxy_id} /* PBXContainerItemProxy */;\n')
        f.write('\t\t};\n')
        f.write('/* End PBXTargetDependency section */\n\n')
        
        # --- XCBuildConfiguration Section ---
        f.write('/* Begin XCBuildConfiguration section */\n')
        
        # Project Level Configurations
        f.write(f'\t\t{bc_proj_debug_id} /* Debug */ = {{\n')
        f.write('\t\t\tisa = XCBuildConfiguration;\n')
        f.write('\t\t\tbuildSettings = {\n')
        f.write('\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;\n')
        f.write('\t\t\t\tCLANG_ANALYZER_NONNULL = YES;\n')
        f.write('\t\t\t\tCLANG_ANALYZER_NUMBER_OBJECT_CONVERSION = YES_AGGRESSIVE;\n')
        f.write('\t\t\t\tCLANG_CXX_LANGUAGE_STANDARD = "gnu++20";\n')
        f.write('\t\t\t\tCLANG_ENABLE_MODULES = YES;\n')
        f.write('\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;\n')
        f.write('\t\t\t\tCLANG_ENABLE_OBJC_WEAK = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_BLOCK_TYPE_IS_INVALID = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_BOOL_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_COMMA = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_CONSTANT_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_DIRECT_OBJC_PRAGMA_MODIFY = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_DOCUMENTATION_COMMENTS = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_EMPTY_BODY = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_ENUM_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_INFINITE_RECURSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_INT_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_NON_LITERAL_NULL_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_OBJC_LITERAL_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;\n')
        f.write('\t\t\t\tCLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_RANGE_LOOP_ANALYSIS = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_STRICT_PROTOTYPES = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_SUSPICIOUS_MOVE = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_UNGUARDED_AVAILABILITY = YES_AGGRESSIVE;\n')
        f.write('\t\t\t\tCLANG_WARN_UNREACHABLE_CODE = YES;\n')
        f.write('\t\t\t\tCOPY_PHASE_STRIP = NO;\n')
        f.write('\t\t\t\tDEBUG_INFORMATION_FORMAT = dwarf;\n')
        f.write('\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;\n')
        f.write('\t\t\t\tENABLE_TESTABILITY = YES;\n')
        f.write('\t\t\t\tGCC_C_LANGUAGE_STANDARD = gnu11;\n')
        f.write('\t\t\t\tGCC_DYNAMIC_NO_PIC = NO;\n')
        f.write('\t\t\t\tGCC_NO_COMMON_BLOCKS = YES;\n')
        f.write('\t\t\t\tGCC_OPTIMIZATION_LEVEL = 0;\n')
        f.write('\t\t\t\tGCC_PREPROCESSOR_DEFINITIONS = (\n')
        f.write('\t\t\t\t\t"DEBUG=1",\n')
        f.write('\t\t\t\t\t"$(inherited)",\n')
        f.write('\t\t\t\t);\n')
        f.write('\t\t\t\tGCC_WARN_64_TO_32_BIT_CONVERSION = YES;\n')
        f.write('\t\t\t\tGCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;\n')
        f.write('\t\t\t\tGCC_WARN_UNDECLARED_SELECTOR = YES;\n')
        f.write('\t\t\t\tGCC_WARN_UNINITIALIZED_ACTUAL = YES_AGGRESSIVE;\n')
        f.write('\t\t\t\tGCC_WARN_UNUSED_FUNCTION = YES;\n')
        f.write('\t\t\t\tGCC_WARN_UNUSED_VARIABLE = YES;\n')
        f.write('\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;\n')
        f.write('\t\t\t\tMTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;\n')
        f.write('\t\t\t\tMTL_FAST_MATH = YES;\n')
        f.write('\t\t\t\tONLY_ACTIVE_ARCH = YES;\n')
        f.write('\t\t\t\tSDKROOT = iphoneos;\n')
        f.write('\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;\n')
        f.write('\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-Onone";\n')
        f.write('\t\t\t};\n')
        f.write('\t\t\tname = Debug;\n')
        f.write('\t\t};\n')
        
        f.write(f'\t\t{bc_proj_release_id} /* Release */ = {{\n')
        f.write('\t\t\tisa = XCBuildConfiguration;\n')
        f.write('\t\t\tbuildSettings = {\n')
        f.write('\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;\n')
        f.write('\t\t\t\tCLANG_ANALYZER_NONNULL = YES;\n')
        f.write('\t\t\t\tCLANG_ANALYZER_NUMBER_OBJECT_CONVERSION = YES_AGGRESSIVE;\n')
        f.write('\t\t\t\tCLANG_CXX_LANGUAGE_STANDARD = "gnu++20";\n')
        f.write('\t\t\t\tCLANG_ENABLE_MODULES = YES;\n')
        f.write('\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;\n')
        f.write('\t\t\t\tCLANG_ENABLE_OBJC_WEAK = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_BLOCK_TYPE_IS_INVALID = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_BOOL_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_COMMA = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_CONSTANT_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_DIRECT_OBJC_PRAGMA_MODIFY = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_DOCUMENTATION_COMMENTS = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_EMPTY_BODY = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_ENUM_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_INFINITE_RECURSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_INT_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_NON_LITERAL_NULL_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_OBJC_LITERAL_CONVERSION = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;\n')
        f.write('\t\t\t\tCLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_RANGE_LOOP_ANALYSIS = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_STRICT_PROTOTYPES = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_SUSPICIOUS_MOVE = YES;\n')
        f.write('\t\t\t\tCLANG_WARN_UNGUARDED_AVAILABILITY = YES_AGGRESSIVE;\n')
        f.write('\t\t\t\tCLANG_WARN_UNREACHABLE_CODE = YES;\n')
        f.write('\t\t\t\tCOPY_PHASE_STRIP = YES;\n')
        f.write('\t\t\t\tDEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";\n')
        f.write('\t\t\t\tENABLE_NS_ASSERTIONS = NO;\n')
        f.write('\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;\n')
        f.write('\t\t\t\tGCC_C_LANGUAGE_STANDARD = gnu11;\n')
        f.write('\t\t\t\tGCC_NO_COMMON_BLOCKS = YES;\n')
        f.write('\t\t\t\tGCC_WARN_64_TO_32_BIT_CONVERSION = YES;\n')
        f.write('\t\t\t\tGCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;\n')
        f.write('\t\t\t\tGCC_WARN_UNDECLARED_SELECTOR = YES;\n')
        f.write('\t\t\t\tGCC_WARN_UNINITIALIZED_ACTUAL = YES_AGGRESSIVE;\n')
        f.write('\t\t\t\tGCC_WARN_UNUSED_FUNCTION = YES;\n')
        f.write('\t\t\t\tGCC_WARN_UNUSED_VARIABLE = YES;\n')
        f.write('\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;\n')
        f.write('\t\t\t\tMTL_ENABLE_DEBUG_INFO = NO;\n')
        f.write('\t\t\t\tMTL_FAST_MATH = YES;\n')
        f.write('\t\t\t\tSDKROOT = iphoneos;\n')
        f.write('\t\t\t\tSWIFT_COMPILATION_MODE = wholemodule;\n')
        f.write('\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-O";\n')
        f.write('\t\t\t\tVALIDATE_PRODUCT = YES;\n')
        f.write('\t\t\t};\n')
        f.write('\t\t\tname = Release;\n')
        f.write('\t\t};\n')
        
        # App Configurations
        f.write(f'\t\t{bc_app_debug_id} /* Debug */ = {{\n')
        f.write('\t\t\tisa = XCBuildConfiguration;\n')
        f.write('\t\t\tbuildSettings = {\n')
        f.write('\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;\n')
        f.write('\t\t\t\tASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;\n')
        f.write('\t\t\t\tCODE_SIGN_STYLE = Automatic;\n')
        f.write('\t\t\t\tCURRENT_PROJECT_VERSION = 1;\n')
        f.write('\t\t\t\tDEVELOPMENT_ASSET_PATHS = "";\n')
        f.write('\t\t\t\tENABLE_PREVIEWS = YES;\n')
        f.write('\t\t\t\tGENERATE_INFOPLIST_FILE = YES;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_CFBundleDisplayName = NadiShuddhi;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_LSRequiresIPhoneOS = YES;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents = YES;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_UILaunchScreen_Generation = YES;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_UISupportedInterfaceOrientations = "UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight UIInterfaceOrientationPortraitUpsideDown";\n')
        f.write('\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (\n')
        f.write('\t\t\t\t\t"$(inherited)",\n')
        f.write('\t\t\t\t\t"@executable_path/Frameworks",\n')
        f.write('\t\t\t\t);\n')
        f.write('\t\t\t\tMARKETING_VERSION = 1.0;\n')
        f.write('\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = "com.piyushsharma.nadishuddhi";\n')
        f.write('\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";\n')
        f.write('\t\t\t\tSUPPORTED_PLATFORMS = "iphoneos iphonesimulator maccatalyst dsym";\n')
        f.write('\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;\n')
        f.write('\t\t\t\tSWIFT_VERSION = 6.0;\n')
        f.write('\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";\n')  # iPhone & iPad
        f.write('\t\t\t};\n')
        f.write('\t\t\tname = Debug;\n')
        f.write('\t\t};\n')
        
        f.write(f'\t\t{bc_app_release_id} /* Release */ = {{\n')
        f.write('\t\t\tisa = XCBuildConfiguration;\n')
        f.write('\t\t\tbuildSettings = {\n')
        f.write('\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;\n')
        f.write('\t\t\t\tASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;\n')
        f.write('\t\t\t\tCODE_SIGN_STYLE = Automatic;\n')
        f.write('\t\t\t\tCURRENT_PROJECT_VERSION = 1;\n')
        f.write('\t\t\t\tDEVELOPMENT_ASSET_PATHS = "";\n')
        f.write('\t\t\t\tENABLE_PREVIEWS = YES;\n')
        f.write('\t\t\t\tGENERATE_INFOPLIST_FILE = YES;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_CFBundleDisplayName = NadiShuddhi;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_LSRequiresIPhoneOS = YES;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents = YES;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_UILaunchScreen_Generation = YES;\n')
        f.write('\t\t\t\tINFOPLIST_KEY_UISupportedInterfaceOrientations = "UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight UIInterfaceOrientationPortraitUpsideDown";\n')
        f.write('\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (\n')
        f.write('\t\t\t\t\t"$(inherited)",\n')
        f.write('\t\t\t\t\t"@executable_path/Frameworks",\n')
        f.write('\t\t\t\t);\n')
        f.write('\t\t\t\tMARKETING_VERSION = 1.0;\n')
        f.write('\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.piyushsharma.nadishuddhi;\n')
        f.write('\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";\n')
        f.write('\t\t\t\tSUPPORTED_PLATFORMS = "iphoneos iphonesimulator maccatalyst dsym";\n')
        f.write('\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;\n')
        f.write('\t\t\t\tSWIFT_VERSION = 6.0;\n')
        f.write('\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";\n')
        f.write('\t\t\t};\n')
        f.write('\t\t\tname = Release;\n')
        f.write('\t\t};\n')
        
        # Tests Configurations
        f.write(f'\t\t{bc_tests_debug_id} /* Debug */ = {{\n')
        f.write('\t\t\tisa = XCBuildConfiguration;\n')
        f.write('\t\t\tbuildSettings = {\n')
        f.write('\t\t\t\tBUNDLE_LOADER = "$(TEST_HOST)";\n')
        f.write('\t\t\t\tGENERATE_INFOPLIST_FILE = YES;\n')
        f.write('\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;\n')
        f.write('\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (\n')
        f.write('\t\t\t\t\t"$(inherited)",\n')
        f.write('\t\t\t\t\t"@executable_path/Frameworks",\n')
        f.write('\t\t\t\t\t"@loader_path/Frameworks",\n')
        f.write('\t\t\t\t);\n')
        f.write('\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = "com.piyushsharma.nadishuddhi.tests";\n')
        f.write('\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";\n')
        f.write('\t\t\t\tSUPPORTED_PLATFORMS = "iphoneos iphonesimulator maccatalyst";\n')
        f.write('\t\t\t\tSWIFT_VERSION = 6.0;\n')
        f.write('\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";\n')
        f.write(f'\t\t\t\tTEST_HOST = "$(BUILT_PRODUCTS_DIR)/NadiShuddhi.app/NadiShuddhi";\n')
        f.write('\t\t\t};\n')
        f.write('\t\t\tname = Debug;\n')
        f.write('\t\t};\n')
        
        f.write(f'\t\t{bc_tests_release_id} /* Release */ = {{\n')
        f.write('\t\t\tisa = XCBuildConfiguration;\n')
        f.write('\t\t\tbuildSettings = {\n')
        f.write('\t\t\t\tBUNDLE_LOADER = "$(TEST_HOST)";\n')
        f.write('\t\t\t\tGENERATE_INFOPLIST_FILE = YES;\n')
        f.write('\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;\n')
        f.write('\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (\n')
        f.write('\t\t\t\t\t"$(inherited)",\n')
        f.write('\t\t\t\t\t"@executable_path/Frameworks",\n')
        f.write('\t\t\t\t\t"@loader_path/Frameworks",\n')
        f.write('\t\t\t\t);\n')
        f.write('\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.piyushsharma.nadishuddhi.tests;\n')
        f.write('\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";\n')
        f.write('\t\t\t\tSUPPORTED_PLATFORMS = "iphoneos iphonesimulator maccatalyst";\n')
        f.write('\t\t\t\tSWIFT_VERSION = 6.0;\n')
        f.write('\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";\n')
        f.write(f'\t\t\t\tTEST_HOST = "$(BUILT_PRODUCTS_DIR)/NadiShuddhi.app/NadiShuddhi";\n')
        f.write('\t\t\t};\n')
        f.write('\t\t\tname = Release;\n')
        f.write('\t\t};\n')
        
        f.write('/* End XCBuildConfiguration section */\n\n')
        
        # --- XCConfigurationList Section ---
        f.write('/* Begin XCConfigurationList section */\n')
        
        # Project Config List
        f.write(f'\t\t{cl_proj_id} /* Build configuration list for PBXProject "NadiShuddhi" */ = {{\n')
        f.write('\t\t\tisa = XCConfigurationList;\n')
        f.write('\t\t\tbuildConfigurations = (\n')
        f.write(f'\t\t\t\t{bc_proj_debug_id} /* Debug */,\n')
        f.write(f'\t\t\t\t{bc_proj_release_id} /* Release */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tdefaultConfigurationIsVisible = 0;\n')
        f.write('\t\t\tdefaultConfigurationName = Release;\n')
        f.write('\t\t};\n')
        
        # App Config List
        f.write(f'\t\t{cl_app_id} /* Build configuration list for PBXNativeTarget "NadiShuddhi" */ = {{\n')
        f.write('\t\t\tisa = XCConfigurationList;\n')
        f.write('\t\t\tbuildConfigurations = (\n')
        f.write(f'\t\t\t\t{bc_app_debug_id} /* Debug */,\n')
        f.write(f'\t\t\t\t{bc_app_release_id} /* Release */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tdefaultConfigurationIsVisible = 0;\n')
        f.write('\t\t\tdefaultConfigurationName = Release;\n')
        f.write('\t\t};\n')
        
        # Tests Config List
        f.write(f'\t\t{cl_tests_id} /* Build configuration list for PBXNativeTarget "NadiShuddhiTests" */ = {{\n')
        f.write('\t\t\tisa = XCConfigurationList;\n')
        f.write('\t\t\tbuildConfigurations = (\n')
        f.write(f'\t\t\t\t{bc_tests_debug_id} /* Debug */,\n')
        f.write(f'\t\t\t\t{bc_tests_release_id} /* Release */,\n')
        f.write('\t\t\t);\n')
        f.write('\t\t\tdefaultConfigurationIsVisible = 0;\n')
        f.write('\t\t\tdefaultConfigurationName = Release;\n')
        f.write('\t\t};\n')
        
        f.write('/* End XCConfigurationList section */\n')
        
        f.write('\t};\n')
        f.write(f'\trootObject = {proj_id} /* Project object */;\n')
        f.write('}\n')
        
    print("Project successfully generated!")

if __name__ == "__main__":
    main()
