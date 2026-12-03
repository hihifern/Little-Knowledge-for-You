import UIKit

class CategoryTopicViewController: UIViewController {
    @IBOutlet weak var topicImageView: UIImageView!
    @IBOutlet weak var topicNameLabel: UILabel!

    var topicName = ""

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        topicImageView.isHidden = true
        navigationItem.hidesBackButton = true
        navigationController?.setNavigationBarHidden(true, animated: false)

        topicNameLabel.text = topicName
        topicNameLabel.font = .preferredFont(forTextStyle: .largeTitle)
        topicNameLabel.adjustsFontForContentSizeCategory = true
        topicNameLabel.textAlignment = .center
    }
}
