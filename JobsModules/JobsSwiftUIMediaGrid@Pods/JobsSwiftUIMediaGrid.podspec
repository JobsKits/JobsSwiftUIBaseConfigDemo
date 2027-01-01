Pod::Spec.new do |spec|
  spec.name = 'JobsSwiftUIMediaGrid'
  spec.version = '0.1.0'
  spec.summary = 'SwiftUI 媒体九宫格'
  spec.homepage = 'https://github.com/JobsKits/JobsBaseConfig'
  spec.license = { :type => 'MIT' }
  spec.author = 'Jobs'
  spec.platform = :ios, '16.0'
  spec.swift_version = '5.0'
  spec.source = { :path => '.' }
  spec.source_files = 'Core/**/*.swift'
  spec.frameworks = ['SwiftUI', 'UIKit']
  spec.dependency 'JobsMediaGrid'

  spec.test_spec 'Stability' do |test_spec|
    test_spec.source_files = 'Tests/**/*Tests.swift'
    test_spec.frameworks = 'XCTest'
  end
end
