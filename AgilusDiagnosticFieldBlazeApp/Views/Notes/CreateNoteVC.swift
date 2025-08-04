//
//  CreateNoteVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 02/06/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import DropDown
import Speech
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore

class CreateNoteVC: UIViewController {
    @IBOutlet weak var addNoteTitleTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var taskDateTxtFld: MDCOutlinedTextField?
    @IBOutlet var microPhoneBtn: UIButton?
    @IBOutlet var textCount: UILabel?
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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
    }
    
    func setUpUI() {
        speechRecognizer?.delegate = self
        textView?.borderWidth = 1
        textView?.borderColor = .lightGray
        textView?.cornerRadius = 8
        createTaskBtn?.cornerRadius = 25
        
        addNoteTitleTxtFld?.label.text = "Add Title"
        addNoteTitleTxtFld?.setOutlineColor(.darkGray, for: .normal)
        addNoteTitleTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        addNoteTitleTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        taskDateTxtFld?.label.text = "Current Date"
        taskDateTxtFld?.setOutlineColor(.darkGray, for: .normal)
        taskDateTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        taskDateTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        taskDateTxtFld?.delegate = self
        taskDateTxtFld?.inputView = UIView()
        
        // 👉 Set current date
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd-MM-yyyy"
        let currentDateString = dateFormatter.string(from: Date())
        taskDateTxtFld?.text = currentDateString
        
        SFSpeechRecognizer.requestAuthorization { status in
            switch status {
            case .authorized:
                print("Speech recognition authorized.")
            default:
                print("Speech recognition not authorized.")
            }
        }
        addTapGestureToDismissKeyboard()
    }
    
    func addTapGestureToDismissKeyboard() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    func createNotes() async {
        guard validateInputs() else { return }
        let contentText = textView?.text ?? EMPTY
        let base64Content = contentText.data(using: .utf8)?.base64EncodedString() ?? EMPTY

        var payLoad: [String: Any] = [:]
        payLoad = [
            "Title": addNoteTitleTxtFld?.text ?? EMPTY,
            "Content": base64Content
        ]
        
        let request = RestClient.shared.requestForCreate(withObjectType: "ContentNote", fields: payLoad, apiVersion: nil)
        
        do {
            let response = try await RestClient.shared.send(request: request)
            
            if let resultDict = try response.asJson() as? [String: Any] {
                print("Record created successfully! Response: \(resultDict)")
                if let recordId = resultDict["id"] as? String {
                    print("Created Record ID: \(recordId)")
                    SceneDelegate.getSceneDelegate().window?.makeToast(RECORD_CREATED_SUCCESSFULLY)
                    self.backAction()
                }
            }
        } catch {
            if let restError = error as? NSError, let data = restError.userInfo["data"] as? Data {
                if let errorResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]],
                   let firstError = errorResponse.first,
                   let message = firstError["message"] as? String {
                    print("Salesforce Error Message: \(message)")
                    SceneDelegate.getSceneDelegate().window?.makeToast(message)
                } else {
                    let responseString = String(data: data, encoding: .utf8)
                    print("Salesforce Error Response (raw): \(responseString ?? "Unable to decode")")
                    SceneDelegate.getSceneDelegate().window?.makeToast("An unknown error occurred.")
                }
            } else {
                print("Unexpected error: \(error.localizedDescription)")
                SceneDelegate.getSceneDelegate().window?.makeToast(error.localizedDescription)
            }
        }
    }
    
    @IBAction func createNotesAction() {
        Task {
            await createNotes()
        }
    }
    
    func validateInputs() -> Bool {
        if (addNoteTitleTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Notes title is required")
            return false
        }
        
        if (taskDateTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Date is required")
            return false
        }
        
        if (textView?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Description is required")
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

extension CreateNoteVC: SFSpeechRecognizerDelegate {
    func speechRecognizer(_ speechRecognizer: SFSpeechRecognizer, availabilityDidChange available: Bool) {
        DispatchQueue.main.async {
            self.microPhoneBtn?.isEnabled = available
        }
    }
}

extension CreateNoteVC: UITextFieldDelegate, UITextViewDelegate {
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
                textView.setPlaceholder("Write your notes here...")
            } else {
                textView.removePlaceholder()
            }
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        let updatedTextLength = currentText.count - range.length + text.count
        return updatedTextLength <= 1000
    }
    
}
