platform :ios, '14.0'   # Firebase needs iOS 13+; 14.0 is safe

target 'maronApp' do
  use_frameworks!
  pod 'FirebaseCore'
  pod 'FirebaseAuth'
  pod 'FirebaseFirestore'
  pod 'FirebaseStorage'
  pod 'FSCalendar', '~> 2.8'

  target 'maronAppTests' do
    inherit! :search_paths
  end

  target 'maronAppUITests' do
    inherit! :search_paths
  end
end

post_install do |installer|
  installer.pods_project.targets.each do |t|
    t.build_configurations.each do |c|
      c.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '14.0'
      # c.build_settings['EXCLUDED_ARCHS[sdk=iphonesimulator*]'] = 'arm64' # only if needed
    end
  end
end
