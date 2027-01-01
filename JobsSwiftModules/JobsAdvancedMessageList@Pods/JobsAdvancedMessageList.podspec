Pod::Spec.new do |spec|
  spec.name          = 'JobsAdvancedMessageList'
  spec.version       = '0.0.1'
  spec.summary       = 'Configurable UIKit message lists and collections.'
  spec.homepage      = 'https://github.com/JobsKits/JobsBaseConfig'
  spec.license       = { :type => 'Apache-2.0' }
  spec.author        = { 'Jobs' => 'lg295060456@gmail.com' }
  spec.platform      = :ios, '15.0'
  spec.swift_version = '5.0'
  spec.source        = { :path => '.' }
  spec.source_files  = 'Core/**/*.swift'
  spec.frameworks    = ['UIKit']
  spec.dependency 'JobsListCellSwipeActions'
  spec.dependency 'JobsListCellContextMenu'

  spec.test_spec 'Stability' do |test_spec|
    test_spec.source_files = 'Tests/**/*Tests.swift'
    test_spec.frameworks = 'XCTest'
    test_spec.ios.deployment_target = '15.6'
  end
end
