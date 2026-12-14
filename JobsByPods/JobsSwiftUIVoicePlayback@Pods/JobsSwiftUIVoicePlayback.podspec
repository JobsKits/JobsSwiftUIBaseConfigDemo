Pod::Spec.new do |spec|
  spec.name          = 'JobsSwiftUIVoicePlayback'
  spec.version       = '0.0.1'
  spec.summary       = 'Native voice message playback and SwiftUI controls.'
  spec.homepage      = 'https://example.local/JobsSwiftUIVoicePlayback'
  spec.license       = { :type => 'MIT', :file => 'LICENSE' }
  spec.author        = { 'Jobs' => 'lg295060456@gmail.com' }
  spec.platform      = :ios, '15.0'
  spec.swift_version = '5.0'
  spec.source        = { :path => '.' }
  spec.source_files  = 'Core/**/*.swift'
  spec.frameworks    = ['SwiftUI', 'UIKit', 'AVFoundation', 'Combine']

  spec.test_spec 'Stability' do |test_spec|
    test_spec.source_files = 'Tests/**/*Tests.swift'
    test_spec.frameworks = 'XCTest'
    test_spec.requires_app_host = false
  end
end
