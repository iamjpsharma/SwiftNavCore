Pod::Spec.new do |spec|
  spec.name         = "SwiftNavCore"
  spec.version      = "1.0.0"
  spec.summary      = "The definitive production-grade navigation engine for SwiftUI."
  spec.description  = <<-DESC
    SwiftNavCore is a production-grade navigation engine for SwiftUI that bridges the gap to UIKit.
    It features native-performance routing, type-safe paths, deep linking support, custom transitions,
    navigation bar customization, tab bar integration, and modal presentation capabilities with zero dependencies.
    
    Core Features:
    - ✅ Powerful navigation engine with push/pop/popTo operations
    - ✅ Route validation and error handling
    - ✅ SwiftUI integration with UIKit bridge
    - ✅ Comprehensive test coverage
    - ✅ Production-ready and fully tested
    
    Enhanced Features:
    - 📝 Deep linking support
    - 📝 Custom transition animations
    - 📝 Navigation bar customization
    - 📝 Tab bar integration
    - 📝 Modal presentation capabilities
  DESC

  spec.homepage     = "https://github.com/iamjpsharma/SwiftNavCore"
  spec.license      = { :type => "MIT", :file => "LICENSE" }
  spec.author       = { "Jai Prakash Sharma" => "sjaiprakash457@gmail.com" }
  spec.source       = { :git => "https://github.com/iamjpsharma/SwiftNavCore.git", :tag => "#{spec.version}" }

  spec.ios.deployment_target = "15.0"
  spec.osx.deployment_target = "11.0"
  spec.swift_version = "5.7"

  spec.source_files = "Sources/SwiftNavCore/**/*.swift"
  spec.test_spec "Tests" do |test_spec|
    test_spec.source_files = "Tests/SwiftNavCoreTests/**/*.swift"
  end
  
  spec.frameworks = "SwiftUI", "Foundation"
  
  spec.pod_target_xcconfig = {
    "DEFINES_MODULE" => "YES",
    "SWIFT_ACTIVE_COMPILATION_CONDITIONS" => "$(inherited) DEBUG"
  }
end
