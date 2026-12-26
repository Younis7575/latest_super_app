<?php

namespace App\Support;

/**
 * First drafts of the four public pages. They wait in the admin panel (Setup, Pages) and are shown to nobody
 * until the owner has read them and presses "Publish draft".
 */
class PageDrafts
{
    /** What the seeder writes into a page nobody has written yet. */
    public const EMPTY = '<p>Write this page in the admin panel.</p>';

    public static function all(string $app): array
    {
        $app = e($app);

        return ['privacy' => self::privacy($app), 'terms' => self::terms($app), 'contact' => self::contact($app), 'support' => self::support($app)];
    }

    private static function privacy(string $app): string
    {
        return <<<HTML
<p>This page explains which information {$app} collects in its app and on its website, what it is used for, and what you can do about it. "We" means the operator of {$app}.</p>
<h2>What we collect</h2>
<ul>
<li><strong>Your account:</strong> name, email address, phone number, profile picture and password. The password is stored only in a scrambled form that we can not read.</li>
<li><strong>Your orders and bookings:</strong> what you ordered or booked, delivery addresses, notes, prescriptions you upload, prices, how you paid, and your ratings and reviews.</li>
<li><strong>Your wallet:</strong> balance, payments, transfers and refunds.</li>
<li><strong>Location:</strong> the address or map point you choose, and your phone's position if you allow it. A driver's position is sent while the driver is online, and the customer sees it during the order.</li>
<li><strong>Appointments and records:</strong> what you write when you book a doctor or a lawyer, and what you save yourself in sections such as Health Records, Notes or Tasks.</li>
<li><strong>What you share:</strong> messages, posts, comments, pictures and files you send in the app.</li>
<li><strong>Partners:</strong> drivers and shops also give us vehicle, shop and payout details and the documents we ask for.</li>
<li><strong>Technical data:</strong> an address for notifications on your phone, and the server's normal records, such as the IP address and time of a request.</li>
</ul>
<h2>What we use it for</h2>
<ul>
<li>to run your account and carry out your orders, rides, bookings and payments;</li>
<li>to show you shops, drivers and services near you, and to work out delivery fees;</li>
<li>to send you messages about your orders;</li>
<li>to answer you when you write to us;</li>
<li>to prevent misuse, and to keep the records the law asks for.</li>
</ul>
<p>We do not sell your personal information.</p>
<h2>Who sees it</h2>
<ul>
<li><strong>The people who serve you.</strong> The shop, driver, doctor, lawyer or other provider sees what is needed for your order or appointment, for example your name, phone number and address.</li>
<li><strong>Other users</strong> see what you post in public sections, and your name and picture next to a review.</li>
<li><strong>Companies that provide technology:</strong> our hosting company stores the data; Google delivers the notifications, and signs you in if you choose Google; map services based on OpenStreetMap receive the place you search for or point at.</li>
<li><strong>Authorities,</strong> when the law requires it.</li>
</ul>
<p>Some sections open the website of another company inside the app. That company's own privacy policy applies there.</p>
<h2>How long we keep it</h2>
<p>We keep your information while you have an account. You can delete the account in the app under More, Delete Account. We then remove your name, email address, phone number and picture from it and switch it off. Records of finished orders and payments stay, because shops, drivers and the law need them.</p>
<h2>Your choices</h2>
<ul>
<li>You can see and correct your profile and addresses at any time.</li>
<li>You can switch off location and notifications in your phone's settings. Some functions will then not work.</li>
<li>You can ask us for a copy of your information, or ask us to correct or delete it.</li>
</ul>
<h2>Cookies on the website</h2>
<p>The website uses only the cookies it needs to keep you signed in, remember your basket and protect the forms. It has no advertising cookies.</p>
<h2>Children</h2>
<p>Children may use {$app} only with the permission of a parent or guardian. If a child has given us information without it, please tell us and we will delete it.</p>
<h2>Safety</h2>
<p>Data travels over an encrypted connection, and only people who need it for their work may see it. No system is perfectly safe, so please choose a strong password and do not share it.</p>
<h2>Changes and questions</h2>
<p>If we change this page, the new version appears here. For any question or request about your information, please use the form on the Contact page.</p>
HTML;
    }

    private static function terms(string $app): string
    {
        return <<<HTML
<p>These terms apply when you use the {$app} app or website. "We" means the operator of {$app}. By creating an account or placing an order you agree to them.</p>
<h2>What {$app} does</h2>
<p>{$app} brings customers together with shops, restaurants, drivers, doctors, lawyers and other providers. Unless a page says that we are the seller, the provider supplies the goods or the service, and is responsible for it.</p>
<h2>Your account</h2>
<ul>
<li>Give correct information and keep it up to date.</li>
<li>Keep your password to yourself. You are responsible for what happens through your account, so tell us at once if somebody else uses it.</li>
<li>Children may use {$app} only with the permission of a parent or guardian.</li>
</ul>
<h2>Orders and bookings</h2>
<ul>
<li>You see the price, the tax and the delivery fee before you confirm.</li>
<li>An order is accepted when the provider starts on it. A provider can refuse an order, for example when something is sold out.</li>
<li>Delivery times are estimates.</li>
<li>You can cancel an order yourself until the provider has accepted it. After that, please contact support.</li>
</ul>
<h2>Paying and refunds</h2>
<ul>
<li>You can pay with the methods offered at checkout, such as cash on delivery or your {$app} wallet.</li>
<li>If an order that was paid from the wallet is cancelled, the amount goes back to your wallet.</li>
<li>If something is missing, damaged or wrong, tell us as soon as you can, with your order code and, if possible, a photo. We will look at it together with the provider.</li>
<li>The wallet is for paying inside {$app}. It is not a bank account and earns no interest.</li>
</ul>
<h2>Health, legal and other advice</h2>
<p>Doctors, lawyers and other professionals on {$app} are independent and responsible for their own advice. General information in the app does not replace a visit. <strong>In an emergency, call your local emergency number.</strong></p>
<h2>Sections with their own rules</h2>
<p>Some sections, for example betting, may be used only by adults and only where the law allows it. You are responsible for following the law of the place where you are.</p>
<h2>What is not allowed</h2>
<ul>
<li>anything illegal, false, hateful or abusive;</li>
<li>posting other people's pictures, texts or private information without permission;</li>
<li>false orders, false reviews or misuse of vouchers;</li>
<li>attempts to disturb or break into the service.</li>
</ul>
<p>We may remove such content and switch off the account.</p>
<h2>What you post</h2>
<p>What you post stays yours. You allow us to store it and show it in {$app} so that the service can work.</p>
<h2>Drivers, shops and professionals</h2>
<p>Partners work on their own account. They must hold the licences and insurance their work needs, describe their offer truthfully and pay their own taxes. The commission is agreed with each partner.</p>
<h2>Our responsibility</h2>
<p>We work to keep {$app} running, but can not promise that it is always available or free of errors. We are not responsible for what independent providers do, as far as the law allows this. Nothing here takes away rights that the law gives you as a consumer.</p>
<h2>Changes and the law that applies</h2>
<p>We can change these terms. The new version appears here, and we will tell you about important changes. The law of the country where the operator of {$app} is based applies, together with the consumer protection of the place where you live.</p>
<h2>Questions</h2>
<p>Please use the form on the Contact page.</p>
HTML;
    }

    private static function contact(string $app): string
    {
        return <<<HTML
<p>Do you have a question, an idea or a complaint? Write to us with the form on this page. We will answer by email or phone.</p>
<ul>
<li><strong>About an order:</strong> please add the order code. You find it under Orders.</li>
<li><strong>About your information:</strong> you can ask us for a copy, a correction or the deletion of what we store about you.</li>
<li><strong>Shops, drivers and professionals:</strong> tell us what you do and where you work, and we will help you to get started on {$app}.</li>
</ul>
HTML;
    }

    private static function support(string $app): string
    {
        return <<<HTML
<p>Most things can be solved here in a minute. If not, send us a message with the form on this page.</p>
<h2>Where is my order?</h2>
<p>Open Orders and choose the order. You see each step there, and the driver once one is on the way.</p>
<h2>How do I cancel?</h2>
<p>Open the order and press Cancel. This works until the shop has accepted it. If you paid from your wallet, the money goes back there at once.</p>
<h2>Something is missing or wrong</h2>
<p>Send us the order code, what is wrong and how we can reach you.</p>
<h2>The shop says that my address is out of range</h2>
<p>Each shop delivers up to a certain distance. Choose another address or a shop closer to you.</p>
<h2>How do I add money to my wallet?</h2>
<p>Online top-up is not available yet. Please send us a message.</p>
<h2>How do I delete my account?</h2>
<p>In the {$app} app, open More and press Delete Account.</p>
<p><strong>In an emergency, do not write here. Call your local emergency number.</strong></p>
HTML;
    }
}
