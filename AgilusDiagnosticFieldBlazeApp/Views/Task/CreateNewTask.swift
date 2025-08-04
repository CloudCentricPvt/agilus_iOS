//
//  CreateNewTask.swift
//  FieldBlaze
//
//  Created by Sakshi on 26/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import DropDown
import Speech
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore

class CreateNewTask: UIViewController {
    @IBOutlet weak var addTaskTitleTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var statusTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var dueDateTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var taskPriorityTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var assignToTxtFld: MDCOutlinedTextField?
    @IBOutlet var microPhoneBtn: UIButton?
    @IBOutlet var textCount: UILabel?
    @IBOutlet var headingLbl: UILabel?
    @IBOutlet var textView: UITextView?
    @IBOutlet var createTaskBtn: UIButton?
    let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    var recognitionTask: SFSpeechRecognitionTask?
    let audioEngine = AVAudioEngine()
    let dropDown = DropDown()
    var priorityArr = ["High", "Normal", "Low"]
    var tasksWebService = TasksWebService()
    var taskDict: Tasks?
    var dueDatePicker = UIDatePicker()
    var usersArr = [UserModel]()
    let assignToDropDown = DropDown()
    let statusDropDown = DropDown()
    var selectedAssignToId: String? = ""
    var selectedPriorityId: String? = ""
    var selectedStatusId: String? = ""
    var isForUpdate: Bool = false
    var task = Tasks(dict: [:])
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        Task {
            await CreateRequestWebService.shared.fetchPicklistValues(
                objectName: "Task",
                fieldNames: ["Priority", "Status"]
            )
        }
    }
    
    func setUpUI() {
        Utility.getAllUser { success in
            if success {
                self.usersArr = GlobalData.allUsers
            }
        }
        
        speechRecognizer?.delegate = self
        textView?.borderWidth = 1
        textView?.borderColor = .lightGray
        textView?.cornerRadius = 8
        createTaskBtn?.cornerRadius = 25
        
        addTaskTitleTxtFld?.label.text = "Add Task Title"
        addTaskTitleTxtFld?.setOutlineColor(.darkGray, for: .normal)
        addTaskTitleTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        addTaskTitleTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        dueDateTxtFld?.label.text = "Due Date"
        dueDateTxtFld?.setOutlineColor(.darkGray, for: .normal)
        dueDateTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        dueDateTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        statusTxtFld?.label.text = "Status"
        statusTxtFld?.setOutlineColor(.darkGray, for: .normal)
        statusTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        statusTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        statusTxtFld?.delegate = self
        statusTxtFld?.inputView = UIView()
        
        
        taskPriorityTxtFld?.label.text = "Task Priority"
        taskPriorityTxtFld?.setOutlineColor(.darkGray, for: .normal)
        taskPriorityTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        taskPriorityTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        taskPriorityTxtFld?.delegate = self
        taskPriorityTxtFld?.inputView = UIView()
        
        assignToTxtFld?.label.text = "Assign To"
        assignToTxtFld?.setOutlineColor(.darkGray, for: .normal)
        assignToTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        assignToTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        assignToTxtFld?.delegate = self
        assignToTxtFld?.inputView = UIView()
        
        SFSpeechRecognizer.requestAuthorization { status in
            switch status {
            case .authorized:
                print("Speech recognition authorized.")
            default:
                print("Speech recognition not authorized.")
            }
        }
        addTapGestureToDismissKeyboard()
        let today = Date()
        dueDatePicker.minimumDate = today
        dueDatePicker.datePickerMode = .date
        dueDatePicker.preferredDatePickerStyle = .wheels
        dueDatePicker.addTarget(self, action: #selector(dateChangedForDueDate(_:)), for: .valueChanged)
        dueDateTxtFld?.inputView = dueDatePicker
        
        if isForUpdate {
            addTaskTitleTxtFld?.text = task.subject
            dueDateTxtFld?.text = task.activityDate
            statusTxtFld?.text = task.status
            taskPriorityTxtFld?.text = task.priority
            assignToTxtFld?.text = task.owner?.name
            textView?.text = task.description
            headingLbl?.text = "Edit Task"
        } else {
            headingLbl?.text = "Create Task"
        }
    }
    
    @objc func dateChangedForDueDate(_ sender: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        dueDateTxtFld?.text = formatter.string(from: sender.date)
    }
    
    func addTapGestureToDismissKeyboard() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    func createTasks() async {
        guard validateInputs() else { return }
        
        var payLoad: [String: Any] = [
            "Priority": taskPriorityTxtFld?.text ?? EMPTY,
            "Status": statusTxtFld?.text ?? EMPTY,
            "Subject": addTaskTitleTxtFld?.text ?? EMPTY,
            "ActivityDate": dueDateTxtFld?.text ?? EMPTY,
            "OwnerId": Defaults.userId ?? EMPTY,
            "Description": textView?.text ?? EMPTY,
        ]
        
        do {
            if isForUpdate, let taskId = taskDict?.id {
                let request = RestClient.shared.requestForUpdate(
                    withObjectType: "Task",
                    objectId: taskId,
                    fields: payLoad,
                    apiVersion: "v63.0"
                )
                
                let response = try await RestClient.shared.send(request: request)
                print("✅ Task updated successfully: \(response)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast(TASK_UPDATED)
                    self.backAction()
                }
                
            } else {
                let request = RestClient.shared.requestForCreate(
                    withObjectType: "Task",
                    fields: payLoad,
                    apiVersion: "v63.0"
                )
                
                let response = try await RestClient.shared.send(request: request)
                if let resultDict = try response.asJson() as? [String: Any],
                   let recordId = resultDict["id"] as? String {
                    print("✅ Created Task ID: \(recordId)")
                    DispatchQueue.main.async {
                        SceneDelegate.getSceneDelegate().window?.makeToast(TASK_ADDED)
                        self.backAction()
                    }
                }
            }
            
        } catch {
            handleSalesforceError(error)
        }
    }
    
    private func handleSalesforceError(_ error: Error) {
        if let restError = error as? NSError, let data = restError.userInfo["data"] as? Data {
            if let errorResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]],
               let firstError = errorResponse.first,
               let message = firstError["message"] as? String {
                SceneDelegate.getSceneDelegate().window?.makeToast(message)
            } else {
                let responseString = String(data: data, encoding: .utf8)
                SceneDelegate.getSceneDelegate().window?.makeToast("An unknown error occurred.")
            }
        } else {
            SceneDelegate.getSceneDelegate().window?.makeToast(error.localizedDescription)
        }
    }
    
    @IBAction func createTaskAction() {
        Task {
            await createTasks()
        }
    }
    
    func validateInputs() -> Bool {
        if (addTaskTitleTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Task title is required")
            return false
        }
        
        if (taskPriorityTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Task priority is required")
            return false
        }
        
        if (textView?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Account Type is required")
            return false
        }
        return true
    }
    
    func showValidationAlert(message: String) {
        let alert = UIAlertController(title: "Validation Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func startRecording() {
        if recognitionTask != nil {
            recognitionTask?.cancel()
            recognitionTask = nil
        }
        
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try? audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let inputNode = audioEngine.inputNode as AVAudioInputNode? else {
            fatalError("Audio engine has no input node")
        }
        
        guard let recognitionRequest = recognitionRequest else {
            fatalError("Unable to create request")
        }
        recognitionRequest.shouldReportPartialResults = true
        
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            if let result = result {
                let text = result.bestTranscription.formattedString
                self?.textView?.text = text
                self?.textCount?.text = "\(text.count)"
            }
            
            if error != nil || (result?.isFinal ?? false) {
                self?.audioEngine.stop()
                inputNode.removeTap(onBus: 0)
                self?.recognitionRequest = nil
                self?.recognitionTask = nil
            }
        }
        
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        audioEngine.prepare()
        try? audioEngine.start()
    }
    
    func stopRecording() {
        audioEngine.stop()
        recognitionRequest?.endAudio()
    }
    
    @IBAction func micButtonTapped(_ sender: UIButton) {
        print("Microphone button tapped")
        if audioEngine.isRunning {
            stopRecording()
            print("Stopped recording")
            microPhoneBtn?.setTitle("🎤 Start", for: .normal)
        } else {
            startRecording()
            print("Started recording")
            microPhoneBtn?.setTitle("⏹ Stop", for: .normal)
        }
    }
    
}

extension CreateNewTask: SFSpeechRecognizerDelegate {
    func speechRecognizer(_ speechRecognizer: SFSpeechRecognizer, availabilityDidChange available: Bool) {
        DispatchQueue.main.async {
            self.microPhoneBtn?.isEnabled = available
        }
    }
}

extension CreateNewTask: UITextFieldDelegate, UITextViewDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == taskPriorityTxtFld {
            showPriorityDropdown()
            return false
        } else if textField == assignToTxtFld {
            showAssignToDropdown()
            return false
        } else if textField == statusTxtFld {
            showStatusDropdown()
            return false
        }
        return true
    }
    
    func showAssignToDropdown() {
        let usersArrNames: [String] = usersArr.compactMap { $0.name }
        let usersArrIds: [String] = usersArr.compactMap { $0.id }
        print("usersArrNames: \(usersArrNames)")
        print("beatPlanIds: \(usersArrIds)")
        assignToDropDown.anchorView = assignToTxtFld
        assignToDropDown.dataSource = usersArrNames
        assignToDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < usersArrIds.count else { return }
            self?.assignToTxtFld?.text = item
            let selectedId = usersArrIds[index]
            self?.selectedAssignToId = selectedId
            print("Selected selectedAssignToId: \(selectedId)")
        }
        assignToDropDown.show()
    }
    
    func showPriorityDropdown() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["Priority"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }
        print("Priority Labels: \(accountLabel)")
        print("Priority Values: \(accountValue)")
        dropDown.anchorView = taskPriorityTxtFld
        dropDown.dataSource = accountValue
        dropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.taskPriorityTxtFld?.text = item
            self?.selectedPriorityId = accountLabel[index]
            print("Selected Priority: \(self?.selectedPriorityId ?? EMPTY)")
        }
        dropDown.show()
    }
    
    func showStatusDropdown() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["Status"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }
        print("Status Labels: \(accountLabel)")
        print("Status Values: \(accountValue)")
        statusDropDown.anchorView = statusTxtFld
        statusDropDown.dataSource = accountValue
        statusDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.statusTxtFld?.text = item
            self?.selectedStatusId = accountLabel[index]
            print("Selected Status: \(self?.selectedStatusId ?? EMPTY)")
        }
        statusDropDown.show()
    }
    
    func textViewDidChange(_ textView: UITextView) {
        if textView == textView {
            let size = textView.sizeThatFits(CGSize(width: textView.frame.width, height: CGFloat.greatestFiniteMagnitude))
            textView.constraints.forEach { constraint in
                if constraint.firstAttribute == .height {
                    constraint.constant = size.height
                }
            }
            let currentCount = textView.text.count
            textCount?.text = "\(currentCount)"
            if textView.text.isEmpty {
                textView.setPlaceholder("Write your task here...")
            } else {
                textView.removePlaceholder()
            }
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        let updatedTextLength = currentText.count - range.length + text.count
        return updatedTextLength <= 212
    }
}

