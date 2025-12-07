//
//  EditVC.swift
//  Stay Focused
//
//  Created by Ivan Honcharov on 06.12.25.
//

import UIKit
import SpringAnimation
protocol EditVCDelegate : AnyObject {
    func didSaveTask(_ task: TaskItem)
}
final class EditVC: UIViewController {
    //MARK: IBOutlets
    @IBOutlet var titleTextField: UITextField!
    @IBOutlet var descriptionTextView: UITextView!
    @IBOutlet var deadlinePicker: UIDatePicker!
    
    //MARK: Properties
    var task: TaskItem?
    var delegate: EditVCDelegate?
    
    //MARK: View Life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
       
        setupUI()
        setupKeyboardDismiss()
    }
    
    private func setupUI() {
        
        deadlinePicker.datePickerMode = .dateAndTime
        deadlinePicker.minimumDate = Date()
        
        if let task = task {
            titleTextField.text = task.title
            descriptionTextView.text = task.description
            deadlinePicker.date = task.deadline
        } else {
            deadlinePicker.date = Date().addingTimeInterval(3600)
        }
    }
   
    @IBAction func cancelButtonTapped(_ sender: Any) {
        dismiss(animated: true)
    }
    
    @IBAction func saveButtonTapped(_ sender: UIButton) {
        
        let title = titleTextField.text ?? ""
        let description = descriptionTextView.text ?? ""
        let deadline = deadlinePicker.date
        
        var savedTask: TaskItem
        
        if var task = task {
            task.title = title
            task.description = description
            task.deadline = deadline
            savedTask = task
        } else {
            savedTask = TaskItem(title: title, description: description, deadline: deadline)
        }
        delegate?.didSaveTask(savedTask)
        
        // Закрытие экрана корректно для modal и push
        if navigationController?.viewControllers.contains(self) == true {
            navigationController?.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
        print("FHFHFH")
        
    }
    @objc private func dismissKeyboard() {
        view.endEditing(true) // скрывает клавиатуру
    }
    
    func setupKeyboardDismiss() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            tapGesture.cancelsTouchesInView = false // чтобы кнопки и другие элементы работали
            view.addGestureRecognizer(tapGesture)
    }
}
