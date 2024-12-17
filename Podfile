# Uncomment the next line to define a global platform for your project
platform :ios, '17.0'
use_frameworks!

target 'MovieDB1' do
  # use_frameworks!
  pod 'SnapKit'
  pod 'Alamofire'
  pod 'Kingfisher'
  pod 'Moya'
  pod 'lottie-ios'

end

post_install do |installer|
  installer.pods_project.build_configurations.each do |config|
    config.build_settings["EXCLUDED_ARCHS[sdk=iphonesimulator*]"] = "arm64"
  end
end
