require_relative 'JobsPodspecKit'

Pod::Spec.new do |spec|
  spec.name          = 'JobsSwiftUISideDrawer'
  spec.version       = '1.0.0'
  spec.summary       = 'A SwiftUI side drawer with interactive presentation from any screen edge.'
  spec.description   = 'A SwiftUI container with configurable direction, content movement, dimming, edge-open gestures, and interactive dismissal.'
  spec.homepage      = 'https://example.local/JobsSwiftUISideDrawer'
  spec.license       = { :type => 'MIT', :file => 'LICENSE' }
  spec.author        = { 'Jobs' => 'lg295060456@gmail.com' }
  spec.platform      = :ios, '17.0'
  spec.swift_version = '5.0'
  spec.source        = { :path => '.' }
  spec.source_files  = 'Core/**/*.swift'
  spec.frameworks    = ['SwiftUI', 'UIKit']

  JobsPodspecKitForJobsSwiftUISideDrawer.apply_standard_exclude_files(spec)
  JobsPodspecKitForJobsSwiftUISideDrawer.apply_standard_xcconfig(spec)

  spec.test_spec 'Stability' do |test_spec|
    test_spec.source_files = 'Tests/**/*Tests.swift'
    test_spec.exclude_files = '**/.DS_Store'
    test_spec.frameworks = 'XCTest'
    test_spec.requires_app_host = false
  end
end
