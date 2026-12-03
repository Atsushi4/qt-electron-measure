#include <QApplication>
#include <QLabel>
#include <QPushButton>
#include <QVBoxLayout>
#include <cstdio>

class Window : public QWidget
{
public:
    Window()
    {
        setWindowTitle("Hello Measure");
        resize(400, 300);
        auto *label = new QLabel("Clicked 0 times");
        auto *button = new QPushButton("Click");
        auto *layout = new QVBoxLayout(this);
        layout->addWidget(label);
        layout->addWidget(button);
        connect(button, &QPushButton::clicked, label, [this, label] {
            label->setText(QString("Clicked %1 times").arg(++m_clicks));
        });
    }

protected:
    void paintEvent(QPaintEvent *event) override
    {
        QWidget::paintEvent(event);
        if (!m_reported) {
            m_reported = true;
            std::puts("READY");
            std::fflush(stdout);
        }
    }

private:
    int m_clicks = 0;
    bool m_reported = false;
};

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    Window window;
    window.show();
    return app.exec();
}
