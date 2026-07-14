const express = require('express');
const mysql = require('mysql2/promise');
const path = require('path');

const app = express();
const PORT = 8080;


app.use(express.urlencoded({ extended: true }));


app.use(express.static('public'));       

app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));

const db = mysql.createPool({
    host: 'localhost',
    user: 'root',          
    password: 'natembea',           
    database: 'cc_luxe_decor'  
});


app.get('/', async (req, res) => {
    try {
        const [services] = await db.query('SELECT * FROM services WHERE is_active = TRUE ORDER BY display_order');
        res.render('index', { services });
    } catch (err) {
        console.error(err);
        res.render('index', { services: [] });
    }
});

app.get('/services', async (req, res) => {
    try {
        const [services] = await db.query('SELECT * FROM services WHERE is_active = TRUE ORDER BY display_order');
        res.render('services', { services });
    } catch (err) {
        res.render('services', { services: [] });
    }
});

app.get('/gallery', async (req, res) => {
    try {
        const [galleryImages] = await db.query('SELECT * FROM gallery_images ORDER BY display_order');
        res.render('gallery', { galleryImages });
    } catch (err) {
        res.render('gallery', { galleryImages: [] });
    }
});

app.get('/contact', (req, res) => {
    res.render('contact', { success: false, error: null });
});


app.post('/inquire', async (req, res) => {
    const { full_name, event_date, message } = req.body;
    
    try {
        await db.query(
            'INSERT INTO inquiries (full_name, email, phone, event_date, message, status) VALUES (?, NULL, NULL, ?, ?, "new")',
            [full_name, event_date || null, message]
        );
        res.render('contact', { success: true, error: null });
    } catch (err) {
        console.error(err);
        res.render('contact', { success: false, error: 'Something went wrong. Please try again.' });
    }
});


app.listen(PORT, () => {
    console.log(`Server is running at http://localhost:${PORT}`);
});