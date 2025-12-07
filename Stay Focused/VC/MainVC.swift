//
//  MainVC.swift
//  Stay Focused
//
//  Created by Ivan Honcharov on 06.12.25.
//

import UIKit

class MainVC: UIViewController, EditVCDelegate {

    
    // MARK: IBOutlets
    @IBOutlet var taskView: UIView!
    @IBOutlet var taskLabel: UILabel!
    @IBOutlet var descriptionLabel: UILabel!
    @IBOutlet var timerLabel: UILabel!
    @IBOutlet var pageControl: UIPageControl!
    
    // MARK: - Properties
    let taskManager = TaskManager.shared
    var currentIndex = 0
    var timer: Timer?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupTaskView()
        setupGestures()
        setupPageControl()
        setupTimer()
        updateUI()
    }
    
    // MARK: - Navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showEditTask",
           let editVC = segue.destination as? EditVC {
            if let index = sender as? Int {
                editVC.task = taskManager.tasks[index]
            }
            editVC.delegate = self
        }
        
    }
    
    // MARK: - UI Setup
    private func setupTaskView() {
        taskView.layer.cornerRadius = 20
        taskView.layer.shadowColor = UIColor.black.cgColor
        taskView.layer.shadowOpacity = 0.2
        taskView.layer.shadowRadius = 8
    }
    
    private func setupPageControl() {
        pageControl.numberOfPages = taskManager.tasks.count
        pageControl.currentPage = currentIndex
        pageControl.pageIndicatorTintColor = .systemGray4
        pageControl.currentPageIndicatorTintColor = .label
        pageControl.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
    }
    
    // MARK: - Actions
    @IBAction func addButtonTapped(_ sender: Any) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let editVC = storyboard.instantiateViewController(withIdentifier: "EditVC") as? EditVC {
                editVC.delegate = self
                navigationController?.pushViewController(editVC, animated: true)
            }
    }
    
    // MARK: - UI Update
    private func updateUI() {
        guard !taskManager.tasks.isEmpty else {
            taskLabel.text = "No tasks"
            descriptionLabel.text = ""
            timerLabel.text = ""
            return
        }
        
        let task = taskManager.tasks[currentIndex]
        taskLabel.text = task.title
        descriptionLabel.text = task.description
        pageControl.currentPage = currentIndex
        
        updateTimerLabel()
    }
    
    // MARK: - Timer
    private func setupTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.updateTimerLabel()
        }
    }
    
    private func updateTimerLabel() {
        guard !taskManager.tasks.isEmpty else { return }
        
        let deadline = taskManager.tasks[currentIndex].deadline
        let remaining = Int(deadline.timeIntervalSinceNow)
        
        if remaining <= 0 {
            timerLabel.text = "Time’s up"
            return
        }
        
        let h = remaining / 3600
        let m = (remaining % 3600) / 60
        let s = remaining % 60
        
        timerLabel.text = String(format: "%02d:%02d:%02d", h, m, s)
    }
    
    // MARK: - Gestures
    private func setupGestures() {
        let swipeUp = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeUp.direction = .up
        
        let swipeDown = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeDown.direction = .down
        
        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeLeft.direction = .left
        
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeRight.direction = .right
        
        taskView.addGestureRecognizer(swipeUp)
        taskView.addGestureRecognizer(swipeDown)
        taskView.addGestureRecognizer(swipeLeft)
        taskView.addGestureRecognizer(swipeRight)
    }
    
    // MARK: - Swipe Logic
    @objc private func handleSwipe(_ gesture: UISwipeGestureRecognizer) {
        switch gesture.direction {
        case .up:
            markTaskAsFailed()
        case .down:
            markTaskAsCompleted()
        case .left:
            showNext()
        case .right:
            showPrevious()
        default:
            break
        }
    }
    
    private func showNext() {
        guard currentIndex < taskManager.tasks.count - 1 else { return }
        currentIndex += 1
        updateUI()
    }
    
    private func showPrevious() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
        updateUI()
    }
    
    // MARK: - Task State
    private func markTaskAsCompleted() {
        var task = taskManager.tasks[currentIndex]
        task.isCompleted = true
        taskManager.update(task)
        
        animateCard(color: .systemGreen)
    }
    func didSaveTask(_ task: TaskItem) {
        if let index = taskManager.tasks.firstIndex(where: { $0.id == task.id}) {
            taskManager.update(task)
            currentIndex = index
        } else {
            taskManager.add(task)
            currentIndex = taskManager.tasks.count - 1
        }
        updateUI()
        setupPageControl()
    }
    
    private func markTaskAsFailed() {
        var task = taskManager.tasks[currentIndex]
        task.isCompleted = false
        taskManager.update(task)
        
        animateCard(color: .systemRed)
    }
    
    // MARK: - Animation
    private func animateCard(color: UIColor) {
        UIView.animate(withDuration: 0.2, animations: {
            self.taskView.backgroundColor = color
            self.taskView.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.taskView.backgroundColor = .systemBackground
                self.taskView.transform = .identity
            }
        }
    }
}
