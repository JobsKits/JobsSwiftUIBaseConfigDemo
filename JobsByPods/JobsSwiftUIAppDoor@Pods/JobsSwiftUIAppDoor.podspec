Pod::Spec.new do |spec|
  spec.name          = 'JobsSwiftUIAppDoor'
  spec.version       = '1.0.0'
  spec.summary       = 'Reusable login, registration and recovery cards for SwiftUI.'
  spec.homepage      = 'https://example.local/JobsSwiftUIAppDoor'
  spec.license       = { :type => 'MIT', :file => 'LICENSE' }
  spec.author        = { 'Jobs' => 'lg295060456@gmail.com' }
  spec.platform      = :ios, '17.0'
  spec.swift_version = '5.0'
  spec.source        = { :path => '.' }
  spec.source_files  = 'Core/**/*.swift'
  spec.frameworks    = ['SwiftUI', 'UIKit']
end
