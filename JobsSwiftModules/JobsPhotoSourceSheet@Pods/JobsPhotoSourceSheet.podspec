Pod::Spec.new do |spec|
  spec.name          = 'JobsPhotoSourceSheet'
  spec.version       = '0.0.1'
  spec.summary       = 'Reusable photo library and camera source sheet.'
  spec.homepage      = 'https://github.com/JobsKits/JobsBaseConfig'
  spec.license       = { :type => 'Apache-2.0' }
  spec.author        = { 'Jobs' => 'lg295060456@gmail.com' }
  spec.platform      = :ios, '15.0'
  spec.swift_version = '5.0'
  spec.source        = { :path => '.' }
  spec.source_files  = 'Core/**/*.swift'
  spec.frameworks    = ['UIKit']

  spec.test_spec 'Stability' do |test_spec|
    test_spec.source_files = 'Tests/**/*Tests.swift'
    test_spec.exclude_files = []
    test_spec.frameworks = 'XCTest'
    test_spec.ios.deployment_target = '15.6'
  end
end
