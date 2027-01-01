Pod::Spec.new do |spec|
  spec.name          = 'JobsSwiftUIAvatarHistory'
  spec.version       = '0.0.1'
  spec.summary       = 'Pull-to-expand avatar history for SwiftUI.'
  spec.homepage      = 'https://example.local/JobsSwiftUIAvatarHistory'
  spec.license       = { :type => 'MIT', :file => 'LICENSE' }
  spec.author        = { 'Jobs' => 'lg295060456@gmail.com' }
  spec.platform      = :ios, '16.0'
  spec.swift_version = '5.0'
  spec.source        = { :path => '.' }
  spec.source_files  = 'Core/**/*.swift'
  spec.frameworks    = ['SwiftUI', 'UIKit', 'AVFoundation', 'ImageIO']
  spec.dependency 'JobsPhotoSourceSheet'

  spec.test_spec 'Stability' do |test_spec|
    test_spec.source_files = 'Tests/**/*Tests.swift'
    test_spec.frameworks = 'XCTest'
    test_spec.requires_app_host = false
  end
end
