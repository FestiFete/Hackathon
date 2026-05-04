//
//  SearchTextField.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import UIKit

public class SearchTextField: UITextField {
    
    var leftViewInset: CGFloat = 8.0 // Customize the inset for the left view
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        
        if let leftView = self.leftView {
            // Adjust the frame of the left view
            var leftViewFrame = leftView.frame
            leftViewFrame.origin.x += leftViewInset // Apply inset
            leftView.frame = leftViewFrame
            
            // Set the left view's frame
            self.leftView = leftView // Reassign to ensure the new frame is used
        }
    }
    
    public override func textRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.insetBy(dx: leftViewInset * 4, dy: 0)
    }
    
    public override func editingRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.insetBy(dx: leftViewInset * 4, dy: 0)
    }
}
