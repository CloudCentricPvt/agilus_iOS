//
//  UploadDocumentVC.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 25/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit
import MobileCoreServices
import UniformTypeIdentifiers
import CoreLocation


class UploadDocumentVC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIDocumentPickerDelegate, CLLocationManagerDelegate {
    @IBOutlet var addSelfieBtn: UIButton?
    @IBOutlet var addDocumentBtn: UIButton?
    @IBOutlet var markCompletedBtn: UIButton?
    @IBOutlet var remarkTextView: UITextView?
    @IBOutlet var finishTourBtn: UIButton?
    @IBOutlet var finishTourView: UIView?
    @IBOutlet var contBtn: UIButton?
    @IBOutlet var crossBtn: UIButton?
    var selectedButtonTag: Int?
    var todaysVisitDict: TodaysVisit?
    var locationManager: CLLocationManager?
    var lastKnownLocation: CLLocation?

    
    override func viewDidLoad() {
        super.viewDidLoad()
        markCompletedBtn?.layer.cornerRadius = 25
        crossBtn?.cornerRadius = 15
        contBtn?.cornerRadius = 20
        remarkTextView?.borderWidth = 1
        remarkTextView?.borderColor = .lightGray
        remarkTextView?.layer.cornerRadius = 8.0
        remarkTextView?.layer.masksToBounds = true
        if locationManager == nil {
            locationManager = CLLocationManager()
            locationManager?.delegate = self
            locationManager?.desiredAccuracy = kCLLocationAccuracyBest
            locationManager?.requestWhenInUseAuthorization()
            locationManager?.startUpdatingLocation()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        lastKnownLocation = location
        
        locationManager?.stopUpdatingLocation()
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func uploadAction(_ sender: UIButton) {
        selectedButtonTag = sender.tag
        if sender.tag == 101 {
            let picker = UIImagePickerController()
            picker.delegate = self
            picker.allowsEditing = true
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                picker.sourceType = .camera
                present(picker, animated: true, completion: nil)
            } else {
                showAlert(message: "Camera not available.")
            }
        } else if sender.tag == 102 {
            let types: [UTType] = [UTType.pdf, UTType.image]
            let documentPicker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
            documentPicker.delegate = self
            present(documentPicker, animated: true, completion: nil)
        }
    }
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        if url.pathExtension.lowercased() == "pdf" {
            addDocumentBtn?.setTitle("PDF Selected", for: .normal)
        } else if let image = UIImage(contentsOfFile: url.path) {
            addDocumentBtn?.setImage(image, for: .normal)
            addDocumentBtn?.imageView?.contentMode = .scaleAspectFill
        }
    }
    
    @IBAction func markedCompleteAction() {
        guard let workingWithEditVw = finishTourView else { return }
        
        workingWithEditVw.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        workingWithEditVw.translatesAutoresizingMaskIntoConstraints = false
        
        self.view.addSubview(workingWithEditVw)
        
        NSLayoutConstraint.activate([
            workingWithEditVw.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            workingWithEditVw.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            workingWithEditVw.topAnchor.constraint(equalTo: self.view.topAnchor),
            workingWithEditVw.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
        ])
        
    }
    
    @IBAction func finishTourAction() {
        guard let visitId = todaysVisitDict?.id else {
            showAlert(message: "Visit ID not found.")
            return
        }
        
        guard let remarks = remarkTextView?.text, !remarks.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            showAlert(message: "Please enter remarks before finishing the tour.")
            return
        }
        
        guard let currentLocation = lastKnownLocation else {
            showAlert(message: "Unable to fetch location. Please enable location services.")
            return
        }
        
        // ✅ Round coordinates to avoid NUMBER_OUTSIDE_VALID_RANGE error
        let checkOutLat = Double(String(format: "%.7f", currentLocation.coordinate.latitude)) ?? 0.0
        let checkOutLon = abs(Double(String(format: "%.7f", currentLocation.coordinate.longitude)) ?? 0.0)
        
        // ✅ Date & Time
        let formatter = ISO8601DateFormatter()
        let checkOutTime = formatter.string(from: Date())
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        let todayDate = dateFormatter.string(from: Date())
        
        // ✅ Salesforce Composite/Tree Payload Format
        let payload: [String: Any] = [
            "attributes": [
                "type": "Visit__c",
                "referenceId": "visit_ref"
            ],
            "Date__c": todayDate,
            "Account1__c": todaysVisitDict?.account?.id ?? "",
            "CheckedOutLatitude__c": checkOutLat,
            "CheckedOutLongitude__c": checkOutLon,
            "Comments__c": remarks,
            "Status__c": "Completed",
            "Planned_End_Time__c": checkOutTime
        ]
        
        print("📤 Final Checkout Payload: \(payload)")
        
        // ✅ API Call
        Task {
            await CreateRequestWebService.shared.createRecord(
                ofType: "Visit__c",
                withFields: payload,
                onSuccess: { recordId in
                    DispatchQueue.main.async {
                        self.showAlert(message: "✅ Visit checkout created successfully. ID: \(recordId)")
                        self.navigationController?.popViewController(animated: true)
                    }
                },
                onFailure: { error in
                    DispatchQueue.main.async {
                        self.showAlert(message: "❌ Checkout failed: \(error)")
                    }
                }
            )
        }
    }
    
    @IBAction func crossAction() {
        finishTourView?.removeFromSuperview()
    }
    
    
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {

        var selectedImage: UIImage?

        if let editedImage = info[.editedImage] as? UIImage {
            selectedImage = editedImage
        } else if let originalImage = info[.originalImage] as? UIImage {
            selectedImage = originalImage
        }

        if let image = selectedImage {
            if selectedButtonTag == 101 {
                addSelfieBtn?.setImage(image, for: .normal)
                addSelfieBtn?.imageView?.contentMode = .scaleAspectFill

                // ✅ Immediately call API after image selection
                let locationId = todaysVisitDict?.id ?? EMPTY
                uploadImageToSalesforce(image: image, publishLocationId: locationId)

            } else if selectedButtonTag == 102 {
                addDocumentBtn?.setImage(image, for: .normal)
                addDocumentBtn?.imageView?.contentMode = .scaleAspectFill
                
                // ✅ Call API for document image as well
                let locationId = "a0FIl000000pcEyMAI"
                uploadImageToSalesforce(image: image, publishLocationId: locationId)
            }
        }

        picker.dismiss(animated: true, completion: nil)
    }
    
//    private func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
//        guard let url = urls.first else { return }
//
//        let locationId = "a0FIl000000pcEyMAI"
//
//        if url.pathExtension.lowercased() == "pdf" {
//            addDocumentBtn?.setTitle("PDF Selected", for: .normal)
//
//            // ✅ Convert PDF to Base64 and upload
//            if let pdfData = try? Data(contentsOf: url) {
//                let base64String = pdfData.base64EncodedString()
//                uploadPDFToSalesforce(base64String: base64String, publishLocationId: locationId)
//            }
//
//        } else if let image = UIImage(contentsOfFile: url.path) {
//            addDocumentBtn?.setImage(image, for: .normal)
//            addDocumentBtn?.imageView?.contentMode = .scaleAspectFill
//
//            // ✅ Upload image document
//            uploadImageToSalesforce(image: image, publishLocationId: locationId)
//        }
//    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
    func showAlert(message: String) {
        let alert = UIAlertController(title: "Alert", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true)
    }
    
    func uploadImageToSalesforce(image: UIImage, publishLocationId: String) {
        guard let imageData = image.pngData() else {
            print("❌ Failed to get PNG data from image.")
            return
        }

        let base64String = imageData.base64EncodedString()
        
        let payload: [String: Any] = [
            "Title": "VisitImage",
            "PathOnClient": "visit_image.png",
            "VersionData": base64String,
            "FirstPublishLocationId": publishLocationId
        ]
        
        Task {
            await CreateRequestWebService.shared.createRecord(
                ofType: "ContentVersion",
                withFields: payload,
                onSuccess: { recordId in
                    print("✅ Document uploaded successfully. ID: \(recordId)")
                    DispatchQueue.main.async {
                        self.showAlert(message: "Document uploaded successfully.")
                    }
                },
                onFailure: { errorMessage in
                    print("❌ Upload failed: \(errorMessage)")
                    DispatchQueue.main.async {
                        self.showAlert(message: "Upload failed: \(errorMessage)")
                    }
                }
            )
        }
    }}
