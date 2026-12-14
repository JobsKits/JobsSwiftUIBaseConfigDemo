Pod::Spec.new do |spec|
  spec.name                = 'JobsContactIndex'
  spec.version             = '1.0.0'
  spec.summary             = 'Reusable alphabetic contact list and touch index for iOS.'
  spec.homepage            = 'https://github.com/JobsKits/JobsBaseConfig'
  spec.license             = { :type => 'Apache-2.0' }
  spec.author              = { 'Jobs' => 'lg295060456@gmail.com' }
  spec.platform            = :ios, '12.0'
  spec.swift_version       = '5.0'
  spec.requires_arc        = true
  spec.source              = { :path => '.' }
  spec.source_files        = ['JobsContactIndex.h', 'Core/**/*.{h,m}']
  spec.public_header_files = ['JobsContactIndex.h', 'Core/**/*.h']
  spec.frameworks          = ['UIKit']
  spec.pod_target_xcconfig  = { 'DEFINES_MODULE' => 'YES' }
  spec.dependency 'JobsAvatarInitials'

  spec.test_spec 'Stability' do |test_spec|
    test_spec.source_files = 'Tests/**/*Tests.swift'
    test_spec.frameworks = 'XCTest'
    test_spec.ios.deployment_target = '15.6'
  end
end
