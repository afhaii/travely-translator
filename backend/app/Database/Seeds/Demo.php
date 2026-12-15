<?php
namespace App\Database\Seeds;

class Demo extends \CodeIgniter\Database\Seeder
{
    public function run()
    {
        foreach (['traveler'=>'Ahmad Fikri','erge'=>'Erge','nurradit'=>'Nurradit'] as $key=>$name) {
            $email = $key.'@travely.app';
            if (!$this->db->table('users')->where('email',$email)->countAllResults()) {
                $this->db->table('users')->insert([
                    'name'=>$name, 'email'=>$email, 'password'=>password_hash('travely123',PASSWORD_BCRYPT)
                ]);
            }
        }
    }
}