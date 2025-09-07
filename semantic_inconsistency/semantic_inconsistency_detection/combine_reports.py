#!/usr/bin/env python3
"""
Combine all semantic inconsistency detection reports from subdirectories into a single final report.

This script scans all subdirectories in the semantic inconsistency detection directory,
finds each detection report file, and combines them into a single
final_detection_report.md file with appropriate section headers.
"""

import os
import glob
from datetime import datetime

# Base directory containing all the semantic inconsistency detection reports
BASE_DIR = os.path.dirname(os.path.abspath(__file__))

def get_domain_name(directory_name):
    """Convert directory name to a more readable domain name for the report."""
    # Replace underscores with spaces and capitalize words
    domain_name = directory_name.replace('_', ' ').title()
    return domain_name

def combine_reports():
    """Combine all semantic inconsistency detection reports into a single final report."""
    # Find all subdirectories
    subdirectories = [d for d in os.listdir(BASE_DIR) 
                      if os.path.isdir(os.path.join(BASE_DIR, d))]
    
    # Sort subdirectories alphabetically
    subdirectories.sort()
    
    # Initialize the final report content
    final_report = []
    
    # Add a title and timestamp to the report
    current_time = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    final_report.append("# Comprehensive Semantic Inconsistency Detection Report\n")
    final_report.append(f"*Generated on: {current_time}*\n\n")
    final_report.append("## Table of Contents\n")
    
    # Create a table of contents
    for subdir in subdirectories:
        domain_name = get_domain_name(subdir)
        final_report.append(f"- [{domain_name}](#{subdir})\n")
    
    final_report.append("\n---\n\n")
    
    # Process each subdirectory
    for subdir in subdirectories:
        domain_name = get_domain_name(subdir)
        md_file_path = os.path.join(BASE_DIR, subdir, "semantic_inconsistency_detection.md")
        
        # Check if the markdown file exists
        if os.path.exists(md_file_path):
            # Add a section header with an anchor for the table of contents
            final_report.append(f"<a id='{subdir}'></a>\n")
            final_report.append(f"## {domain_name}\n\n")
            
            # Read the content of the markdown file
            with open(md_file_path, 'r', encoding='utf-8') as f:
                content = f.read()
                
                # Remove the title if it exists (usually the first line starting with #)
                lines = content.split('\n')
                if lines and lines[0].startswith('# '):
                    content = '\n'.join(lines[1:])
                
                final_report.append(content)
                
                # Add a separator between sections
                final_report.append("\n\n---\n\n")
        else:
            print(f"Warning: No semantic_inconsistency_detection.md file found in {subdir}")
    
    # Write the final report to a file
    output_path = os.path.join(BASE_DIR, "final_detection_report.md")
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(''.join(final_report))
    
    print(f"Final report generated at: {output_path}")

if __name__ == "__main__":
    combine_reports() 