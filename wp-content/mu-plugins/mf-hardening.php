<?php
/**
 * Plugin Name: MF Hardening (lab)
 * Description: Drobne utwardzenia – ukrycie wersji i ogólny komunikat logowania.
 */

// Usuń <meta name="generator"> z <head> i z kanałów RSS.
remove_action( 'wp_head', 'wp_generator' );
add_filter( 'the_generator', '__return_empty_string' );

// Jeden komunikat dla złego loginu i złego hasła.
add_filter( 'login_errors', 'mf_generic_login_error' );
function mf_generic_login_error() {
	return esc_html__( 'Nieprawidłowe dane logowania.', 'mf-hardening' );
}

// TODO: rozważ wyłączenie listy użytkowników w REST API dla niezalogowanych
// (endpoint /wp-json/wp/v2/users) – sprawdź, czy nie psuje to motywu i wtyczek.
