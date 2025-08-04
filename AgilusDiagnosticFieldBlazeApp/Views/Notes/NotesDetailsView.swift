//
//  NotesDetailsView.swift
//  FieldBlaze
//
//  Created by Sakshi on 03/06/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class NotesDetailsView: UIViewController {
    @IBOutlet var dateLbl: UILabel?
    @IBOutlet var titleLbl: UILabel?
    @IBOutlet var descriptionLbl: UILabel?
    var notesDict: Notes?
    var dateFormatter = CustomDateFormatter()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
    }
    
    func setUpUI() {
        dateLbl?.text = dateFormatter.formatDateForTasks(notesDict?.createdDate ?? EMPTY)
        titleLbl?.text = notesDict?.title
        descriptionLbl?.text = notesDict?.textPreview
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
}
