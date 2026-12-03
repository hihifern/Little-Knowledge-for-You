import UIKit

class CategoryTopicViewController: UIViewController {
    @IBOutlet weak var topicImageView: UIImageView!
    @IBOutlet weak var topicNameLabel: UILabel!

    var topicName: String { "" }
    var topicSymbolName: String { "" }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        topicImageView.image = UIImage(systemName: topicSymbolName)
        topicImageView.tintColor = .label
        topicImageView.contentMode = .scaleAspectFit
        topicImageView.accessibilityLabel = topicName

        topicNameLabel.text = topicName
        topicNameLabel.font = .preferredFont(forTextStyle: .largeTitle)
        topicNameLabel.adjustsFontForContentSizeCategory = true
        topicNameLabel.textAlignment = .center
    }
}
