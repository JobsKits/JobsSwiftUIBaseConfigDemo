require_relative 'JobsPodspecKit'

Pod::Spec.new do |spec|
  spec.name          = 'JobsSwiftUISearcher'
  spec.version       = '1.0.0'
  spec.summary       = 'Reusable SwiftUI search input, results and local history.'
  spec.homepage      = 'https://example.local/JobsSwiftUISearcher'
  spec.license       = { :type => 'MIT', :file => 'LICENSE' }
  spec.author        = { 'Jobs' => 'lg295060456@gmail.com' }
  spec.platform      = :ios, '17.0'
  spec.swift_version = '5.0'
  spec.source        = { :path => '.' }
  spec.source_files  = 'Core/**/*.swift'
  spec.resource_bundles = {
    'JobsSwiftUISearcherResources' => 'Resource/PrivacyInfo.xcprivacy'
  }
  spec.frameworks = ['Foundation', 'SwiftUI']

  JobsPodspecKitForJobsSwiftUISearcher.apply_standard_exclude_files(spec)
  JobsPodspecKitForJobsSwiftUISearcher.apply_standard_xcconfig(spec)
end
